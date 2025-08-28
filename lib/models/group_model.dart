import 'package:cloud_firestore/cloud_firestore.dart';
import 'group_member_model.dart';

enum GroupType {
  private,
  public,
  broadcast,
}

class GroupModel {
  final String id;
  final String name;
  final String description;
  final String? imageUrl;
  final List<GroupMemberModel> members;
  final String creatorId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final GroupType type;
  final Map<String, dynamic> settings;
  final List<String> admins;
  final bool isArchived;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCount;

  GroupModel({
    required this.id,
    required this.name,
    this.description = '',
    this.imageUrl,
    required this.members,
    required this.creatorId,
    required this.createdAt,
    this.updatedAt,
    this.type = GroupType.private,
    required this.settings,
    required this.admins,
    this.isArchived = false,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSenderId,
    required this.unreadCount,
  });

  factory GroupModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return GroupModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      members: (data['members'] as List?)
              ?.map((memberData) => GroupMemberModel.fromMap(Map<String, dynamic>.from(memberData)))
              .toList() ??
          [],
      creatorId: data['creatorId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      type: GroupType.values.firstWhere(
        (e) => e.toString() == 'GroupType.${data['type']}',
        orElse: () => GroupType.private,
      ),
      settings: Map<String, dynamic>.from(data['settings'] ?? {}),
      admins: List<String>.from(data['admins'] ?? []),
      isArchived: data['isArchived'] ?? false,
      lastMessage: data['lastMessage'],
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate(),
      lastMessageSenderId: data['lastMessageSenderId'],
      unreadCount: Map<String, int>.from(data['unreadCount'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'members': members.map((m) => m.toMap()).toList(),
      'creatorId': creatorId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'type': type.toString().split('.').last,
      'settings': settings,
      'admins': admins,
      'isArchived': isArchived,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime != null ? Timestamp.fromDate(lastMessageTime!) : null,
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCount': unreadCount,
    };
  }

  GroupMemberModel? getMember(String userId) {
    try {
      return members.firstWhere((member) => member.userId == userId);
    } catch (e) {
      return null;
    }
  }

  bool isUserAdmin(String userId) {
    return admins.contains(userId) || creatorId == userId;
  }

  bool canUserAddMembers(String userId) {
    if (!isUserAdmin(userId)) return false;
    return settings['adminsCanAddMembers'] ?? true;
  }

  bool canUserRemoveMembers(String userId) {
    if (!isUserAdmin(userId)) return false;
    return settings['adminsCanRemoveMembers'] ?? true;
  }

  List<String> get participantIds => members.map((m) => m.userId).toList();

  Map<String, String> get participantNames {
    Map<String, String> names = {};
    for (var member in members) {
      names[member.userId] = member.name;
    }
    return names;
  }

  GroupModel copyWith({
    String? name,
    String? description,
    String? imageUrl,
    List<GroupMemberModel>? members,
    DateTime? updatedAt,
    GroupType? type,
    Map<String, dynamic>? settings,
    List<String>? admins,
    bool? isArchived,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    Map<String, int>? unreadCount,
  }) {
    return GroupModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      members: members ?? this.members,
      creatorId: creatorId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      type: type ?? this.type,
      settings: settings ?? this.settings,
      admins: admins ?? this.admins,
      isArchived: isArchived ?? this.isArchived,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
