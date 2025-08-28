import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'message_reaction_model.dart';

enum MessageType {
  text,
  image,
  file,
  voice,
  video,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed,
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime timestamp;
  final String? mediaUrl;
  final String? mediaName;
  final int? mediaSize;
  final String? replyToMessageId;
  final Map<String, dynamic>? metadata;
  final List<MessageReactionModel> reactions;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.content,
    this.type = MessageType.text,
    this.status = MessageStatus.sending,
    required this.timestamp,
    this.mediaUrl,
    this.mediaName,
    this.mediaSize,
    this.replyToMessageId,
    this.metadata,
    this.reactions = const [],
  });

  static String generateId() => const Uuid().v4();

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return MessageModel(
      id: doc.id,
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      content: data['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.toString() == 'MessageType.${data['type']}',
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString() == 'MessageStatus.${data['status']}',
        orElse: () => MessageStatus.sent,
      ),
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      mediaUrl: data['mediaUrl'],
      mediaName: data['mediaName'],
      mediaSize: data['mediaSize'],
      replyToMessageId: data['replyToMessageId'],
      metadata: data['metadata'],
      reactions: (data['reactions'] as List?)
              ?.map((r) => MessageReactionModel.fromMap(Map<String, dynamic>.from(r)))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'content': content,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'timestamp': Timestamp.fromDate(timestamp),
      'mediaUrl': mediaUrl,
      'mediaName': mediaName,
      'mediaSize': mediaSize,
      'replyToMessageId': replyToMessageId,
      'metadata': metadata,
      'reactions': reactions.map((r) => r.toFirestore()).toList(),
    };
  }

  MessageModel copyWith({
    MessageStatus? status,
    String? mediaUrl,
    Map<String, dynamic>? metadata,
    List<MessageReactionModel>? reactions,
  }) {
    return MessageModel(
      id: id,
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      content: content,
      type: type,
      status: status ?? this.status,
      timestamp: timestamp,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaName: mediaName,
      mediaSize: mediaSize,
      replyToMessageId: replyToMessageId,
      metadata: metadata ?? this.metadata,
      reactions: reactions ?? this.reactions,
    );
  }

  bool isFromCurrentUser(String currentUserId) => senderId == currentUserId;

  // Reactions helpers
  Map<String, int> getReactionCounts() {
    final counts = <String, int>{};
    for (final r in reactions) {
      counts[r.emoji] = (counts[r.emoji] ?? 0) + 1;
    }
    return counts;
  }

  bool hasUserReacted(String userId, String emoji) {
    return reactions.any((r) => r.userId == userId && r.emoji == emoji);
  }
}
