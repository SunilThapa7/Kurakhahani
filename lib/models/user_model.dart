import 'package:cloud_firestore/cloud_firestore.dart';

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

  // Backward-compat: some code refers to `uid` instead of `id`.
  String get uid => id;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      profileImage: data['profileImage'],
      isOnline: data['isOnline'] ?? false,
      lastSeen: (data['lastSeen'] is Timestamp)
          ? (data['lastSeen'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
