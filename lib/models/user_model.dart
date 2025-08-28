class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final bool isOnline;
  final DateTime lastSeen;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.isOnline = false,
    required this.lastSeen,
  });
}
