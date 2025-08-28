import 'package:cloud_firestore/cloud_firestore.dart';

class MessageReactionModel {
  final String messageId;
  final String userId;
  final String userName;
  final String emoji;
  final DateTime timestamp;

  MessageReactionModel({
    required this.messageId,
    required this.userId,
    required this.userName,
    required this.emoji,
    required this.timestamp,
  });

  factory MessageReactionModel.fromMap(Map<String, dynamic> data) {
    return MessageReactionModel(
      messageId: data['messageId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      emoji: data['emoji'] ?? '',
      timestamp: (data['timestamp'] is Timestamp)
          ? (data['timestamp'] as Timestamp).toDate()
          : DateTime.tryParse(data['timestamp']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'messageId': messageId,
      'userId': userId,
      'userName': userName,
      'emoji': emoji,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
