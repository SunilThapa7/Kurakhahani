import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/group_model.dart';
import '../models/group_member_model.dart';
import '../models/user_model.dart';

class GroupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _groups => _firestore.collection('groups');
  CollectionReference get _users => _firestore.collection('users');

  String? get currentUserId => _auth.currentUser?.uid;

  Future<String> createGroup({
    required String name,
    String description = '',
    required List<String> memberIds,
    String? imageUrl,
    GroupType type = GroupType.private,
    Map<String, dynamic>? settings,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final currentUser = _auth.currentUser!;
      final currentUserDoc = await _users.doc(currentUserId).get();
      final currentUserData = currentUserDoc.data() as Map<String, dynamic>?;

      List<GroupMemberModel> members = [
        GroupMemberModel(
          userId: currentUserId!,
          name: currentUserData?['name'] ?? currentUser.displayName ?? 'You',
          profileImageUrl: currentUserData?['profileImageUrl'],
          role: GroupMemberRole.admin,
          joinedAt: DateTime.now(),
          addedBy: currentUserId,
        ),
      ];

      for (String memberId in memberIds) {
        if (memberId != currentUserId) {
          final memberDoc = await _users.doc(memberId).get();
          final memberData = memberDoc.data() as Map<String, dynamic>?;

          members.add(GroupMemberModel(
            userId: memberId,
            name: memberData?['name'] ?? 'Unknown User',
            profileImageUrl: memberData?['profileImageUrl'],
            role: GroupMemberRole.member,
            joinedAt: DateTime.now(),
            addedBy: currentUserId,
          ));
        }
      }

      final group = GroupModel(
        id: '',
        name: name,
        description: description,
        imageUrl: imageUrl,
        members: members,
        creatorId: currentUserId!,
        createdAt: DateTime.now(),
        type: type,
        settings: settings ?? _getDefaultGroupSettings(),
        admins: [currentUserId!],
        unreadCount: Map.fromIterables(
          members.map((m) => m.userId),
          List.filled(members.length, 0),
        ),
      );

      final docRef = await _groups.add(group.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create group: $e');
    }
  }

  Stream<List<GroupModel>> getUserGroups() {
    if (currentUserId == null) return Stream.value([]);

    return _groups
        .where('members', arrayContains: {
          'userId': currentUserId,
          'status': 'active',
        })
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GroupModel.fromFirestore(doc))
            .where((group) => group.getMember(currentUserId!)?.isActive == true)
            .toList());
  }

  Future<GroupModel?> getGroup(String groupId) async {
    try {
      final doc = await _groups.doc(groupId).get();
      if (doc.exists) {
        return GroupModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get group: $e');
    }
  }

  Future<void> addMembersToGroup({
    required String groupId,
    required List<String> userIds,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final group = await getGroup(groupId);
      if (group == null) throw Exception('Group not found');

      if (!group.canUserAddMembers(currentUserId!)) {
        throw Exception('No permission to add members');
      }

      List<GroupMemberModel> newMembers = [];
      for (String userId in userIds) {
        if (group.getMember(userId)?.isActive == true) continue;

        final userDoc = await _users.doc(userId).get();
        final userData = userDoc.data() as Map<String, dynamic>?;

        newMembers.add(GroupMemberModel(
          userId: userId,
          name: userData?['name'] ?? 'Unknown User',
          profileImageUrl: userData?['profileImageUrl'],
          role: GroupMemberRole.member,
          joinedAt: DateTime.now(),
          addedBy: currentUserId,
        ));
      }

      if (newMembers.isEmpty) return;

      final updatedMembers = [...group.members, ...newMembers];
      final updatedUnreadCount = Map<String, int>.from(group.unreadCount);
      for (var member in newMembers) {
        updatedUnreadCount[member.userId] = 0;
      }

      await _groups.doc(groupId).update({
        'members': updatedMembers.map((m) => m.toMap()).toList(),
        'unreadCount': updatedUnreadCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add members: $e');
    }
  }

  Future<void> removeMemberFromGroup({
    required String groupId,
    required String userId,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final group = await getGroup(groupId);
      if (group == null) throw Exception('Group not found');

      if (userId == group.creatorId) {
        throw Exception('Cannot remove group creator');
      }

      if (!group.canUserRemoveMembers(currentUserId!)) {
        throw Exception('No permission to remove members');
      }

      final updatedMembers = group.members.map((member) {
        if (member.userId == userId) {
          return member.copyWith(
            status: GroupMemberStatus.removed,
            leftAt: DateTime.now(),
          );
        }
        return member;
      }).toList();

      await _groups.doc(groupId).update({
        'members': updatedMembers.map((m) => m.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to remove member: $e');
    }
  }

  Future<void> leaveGroup(String groupId) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final group = await getGroup(groupId);
      if (group == null) throw Exception('Group not found');

      if (group.creatorId == currentUserId) {
        throw Exception('Group creator cannot leave. Transfer ownership first.');
      }

      final updatedMembers = group.members.map((member) {
        if (member.userId == currentUserId) {
          return member.copyWith(
            status: GroupMemberStatus.left,
            leftAt: DateTime.now(),
          );
        }
        return member;
      }).toList();

      final updatedAdmins = group.admins.where((id) => id != currentUserId).toList();

      await _groups.doc(groupId).update({
        'members': updatedMembers.map((m) => m.toMap()).toList(),
        'admins': updatedAdmins,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to leave group: $e');
    }
  }

  Future<void> updateGroupInfo({
    required String groupId,
    String? name,
    String? description,
    String? imageUrl,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final group = await getGroup(groupId);
      if (group == null) throw Exception('Group not found');

      if (!group.isUserAdmin(currentUserId!)) {
        throw Exception('Only admins can update group info');
      }

      Map<String, dynamic> updates = {
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (imageUrl != null) updates['imageUrl'] = imageUrl;

      await _groups.doc(groupId).update(updates);
    } catch (e) {
      throw Exception('Failed to update group info: $e');
    }
  }

  Future<void> promoteToAdmin({
    required String groupId,
    required String userId,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final group = await getGroup(groupId);
      if (group == null) throw Exception('Group not found');

      if (!group.isUserAdmin(currentUserId!)) {
        throw Exception('Only admins can promote members');
      }

      final updatedMembers = group.members.map((member) {
        if (member.userId == userId) {
          return member.copyWith(role: GroupMemberRole.admin);
        }
        return member;
      }).toList();

      final updatedAdmins = [...group.admins];
      if (!updatedAdmins.contains(userId)) {
        updatedAdmins.add(userId);
      }

      await _groups.doc(groupId).update({
        'members': updatedMembers.map((m) => m.toMap()).toList(),
        'admins': updatedAdmins,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to promote member: $e');
    }
  }

  Future<List<UserModel>> searchUsersForGroup({
    required String groupId,
    required String query,
  }) async {
    if (query.isEmpty) return [];

    try {
      final group = await getGroup(groupId);
      if (group == null) return [];

      final existingMemberIds = group.members
          .where((m) => m.isActive)
          .map((m) => m.userId)
          .toList();

      final snapshot = await _users
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .where((user) => !existingMemberIds.contains(user.uid))
          .toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  Future<void> updateGroupLastMessage({
    required String groupId,
    required String lastMessage,
    required String senderId,
  }) async {
    try {
      await _groups.doc(groupId).update({
        'lastMessage': lastMessage,
        'lastMessageSenderId': senderId,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update group last message: $e');
    }
  }

  Future<void> incrementGroupUnreadCount(String groupId, String senderId) async {
    try {
      final group = await getGroup(groupId);
      if (group == null) return;

      final batch = _firestore.batch();
      final groupRef = _groups.doc(groupId);

      for (var member in group.members) {
        if (member.isActive && member.userId != senderId) {
          batch.update(groupRef, {
            'unreadCount.${member.userId}': FieldValue.increment(1),
          });
        }
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to increment unread count: $e');
    }
  }

  Future<void> markGroupMessagesAsRead(String groupId) async {
    if (currentUserId == null) return;

    try {
      await _groups.doc(groupId).update({
        'unreadCount.$currentUserId': 0,
      });
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  Map<String, dynamic> _getDefaultGroupSettings() {
    return {
      'adminsCanAddMembers': true,
      'adminsCanRemoveMembers': true,
      'membersCanSendMessages': true,
      'membersCanSendMedia': true,
      'membersCanAddOthers': false,
      'disappearingMessages': false,
      'disappearingMessagesDuration': 0,
    };
  }

  Future<void> deleteGroup(String groupId) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final group = await getGroup(groupId);
      if (group == null) throw Exception('Group not found');

      if (group.creatorId != currentUserId) {
        throw Exception('Only group creator can delete the group');
      }

      final messages = await _groups.doc(groupId).collection('messages').get();
      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      await _groups.doc(groupId).delete();
    } catch (e) {
      throw Exception('Failed to delete group: $e');
    }
  }
}
