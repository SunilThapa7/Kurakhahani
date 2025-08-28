import 'package:cloud_firestore/cloud_firestore.dart';

enum GroupMemberRole {
  member,
  admin,
  moderator,
}

enum GroupMemberStatus {
  active,
  left,
  removed,
  banned,
}

class GroupMemberModel {
  final String userId;
  final String name;
  final String? profileImageUrl;
  final GroupMemberRole role;
  final GroupMemberStatus status;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final String? addedBy;
  final Map<String, dynamic>? permissions;

  GroupMemberModel({
    required this.userId,
    required this.name,
    this.profileImageUrl,
    this.role = GroupMemberRole.member,
    this.status = GroupMemberStatus.active,
    required this.joinedAt,
    this.leftAt,
    this.addedBy,
    this.permissions,
  });

  factory GroupMemberModel.fromMap(Map<String, dynamic> data) {
    return GroupMemberModel(
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      role: GroupMemberRole.values.firstWhere(
        (e) => e.toString() == 'GroupMemberRole.${data['role']}',
        orElse: () => GroupMemberRole.member,
      ),
      status: GroupMemberStatus.values.firstWhere(
        (e) => e.toString() == 'GroupMemberStatus.${data['status']}',
        orElse: () => GroupMemberStatus.active,
      ),
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      leftAt: (data['leftAt'] as Timestamp?)?.toDate(),
      addedBy: data['addedBy'],
      permissions: data['permissions'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'role': role.toString().split('.').last,
      'status': status.toString().split('.').last,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'leftAt': leftAt != null ? Timestamp.fromDate(leftAt!) : null,
      'addedBy': addedBy,
      'permissions': permissions,
    };
  }

  bool get isAdmin => role == GroupMemberRole.admin;
  bool get canModerate => role == GroupMemberRole.admin || role == GroupMemberRole.moderator;
  bool get isActive => status == GroupMemberStatus.active;

  GroupMemberModel copyWith({
    String? name,
    String? profileImageUrl,
    GroupMemberRole? role,
    GroupMemberStatus? status,
    DateTime? leftAt,
    Map<String, dynamic>? permissions,
  }) {
    return GroupMemberModel(
      userId: userId,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      status: status ?? this.status,
      joinedAt: joinedAt,
      leftAt: leftAt ?? this.leftAt,
      addedBy: addedBy,
      permissions: permissions ?? this.permissions,
    );
  }
}
