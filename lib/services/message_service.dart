import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/message_model.dart';
import 'chat_service.dart';

class MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ChatService _chatService = ChatService();

  Stream<List<MessageModel>> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  Future<String> sendTextMessage({
    required String chatId,
    required String content,
    String? replyToMessageId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final messageId = MessageModel.generateId();
    final message = MessageModel(
      id: messageId,
      chatId: chatId,
      senderId: user.uid,
      senderName: user.displayName ?? 'Unknown',
      content: content,
      type: MessageType.text,
      status: MessageStatus.sending,
      timestamp: DateTime.now(),
      replyToMessageId: replyToMessageId,
    );

    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(message.toFirestore());

      await _chatService.updateChatLastMessage(
        chatId: chatId,
        lastMessage: content,
        senderId: user.uid,
      );

      await _updateMessageStatus(chatId, messageId, MessageStatus.sent);
      return messageId;
    } catch (e) {
      await _updateMessageStatus(chatId, messageId, MessageStatus.failed);
      throw Exception('Failed to send message: $e');
    }
  }

  Future<String> sendMediaMessage({
    required String chatId,
    required String content,
    required MessageType type,
    required String mediaUrl,
    String? mediaName,
    int? mediaSize,
    String? replyToMessageId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final messageId = MessageModel.generateId();
    final message = MessageModel(
      id: messageId,
      chatId: chatId,
      senderId: user.uid,
      senderName: user.displayName ?? 'Unknown',
      content: content,
      type: type,
      status: MessageStatus.sending,
      timestamp: DateTime.now(),
      mediaUrl: mediaUrl,
      mediaName: mediaName,
      mediaSize: mediaSize,
      replyToMessageId: replyToMessageId,
    );

    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(message.toFirestore());

      await _chatService.updateChatLastMessage(
        chatId: chatId,
        lastMessage: _getMediaMessagePreview(type),
        senderId: user.uid,
      );

      await _updateMessageStatus(chatId, messageId, MessageStatus.sent);
      return messageId;
    } catch (e) {
      await _updateMessageStatus(chatId, messageId, MessageStatus.failed);
      throw Exception('Failed to send media message: $e');
    }
  }

  Future<void> _updateMessageStatus(
    String chatId,
    String messageId,
    MessageStatus status,
  ) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .update({'status': status.toString().split('.').last});
    } catch (e) {
      // best effort
    }
  }

  Future<void> updateMessageStatuses({
    required String chatId,
    required List<String> messageIds,
    required MessageStatus status,
  }) async {
    try {
      final batch = _firestore.batch();
      for (String messageId in messageIds) {
        final messageRef = _firestore
            .collection('chats')
            .doc(chatId)
            .collection('messages')
            .doc(messageId);
        batch.update(messageRef, {
          'status': status.toString().split('.').last
        });
      }
      await batch.commit();
    } catch (e) {
      // best effort
    }
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  String _getMediaMessagePreview(MessageType type) {
    switch (type) {
      case MessageType.image:
        return '📷 Photo';
      case MessageType.file:
        return '📎 File';
      case MessageType.voice:
        return '🎵 Voice message';
      case MessageType.video:
        return '🎥 Video';
      default:
        return 'Message';
    }
  }

  Future<List<MessageModel>> loadMoreMessages({
    required String chatId,
    required DateTime lastMessageTime,
    int limit = 20,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .startAfter([Timestamp.fromDate(lastMessageTime)])
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to load more messages: $e');
    }
  }
}
