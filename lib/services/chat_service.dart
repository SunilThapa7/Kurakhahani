import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _chats => _firestore.collection('chats');
  CollectionReference get _users => _firestore.collection('users');

  String? get currentUserId => _auth.currentUser?.uid;

  Future<String> createOrGetChat(String otherUserId, String otherUserName) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    final existingChat = await _chats
        .where('participantIds', arrayContains: currentUserId)
        .where('isGroup', isEqualTo: false)
        .get();

    for (var doc in existingChat.docs) {
      final chat = ChatModel.fromFirestore(doc);
      if (chat.participantIds.contains(otherUserId)) {
        return doc.id;
      }
    }

    final currentUser = _auth.currentUser!;
    final chatData = {
      'participantIds': [currentUserId!, otherUserId],
      'participantNames': {
        currentUserId!: currentUser.displayName ?? 'You',
        otherUserId: otherUserName,
      },
      'unreadCount': {
        currentUserId!: 0,
        otherUserId: 0,
      },
      'isGroup': false,
      'createdAt': FieldValue.serverTimestamp(),
    };

    final docRef = await _chats.add(chatData);
    return docRef.id;
  }

  Stream<List<ChatModel>> getUserChats() {
    if (currentUserId == null) return Stream.value([]);

    return _chats
        .where('participantIds', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatModel.fromFirestore(doc))
            .toList());
  }

  Future<ChatModel?> getChat(String chatId) async {
    try {
      final doc = await _chats.doc(chatId).get();
      if (doc.exists) {
        return ChatModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get chat: $e');
    }
  }

  Future<void> updateChatLastMessage({
    required String chatId,
    required String lastMessage,
    required String senderId,
  }) async {
    try {
      await _chats.doc(chatId).update({
        'lastMessage': lastMessage,
        'lastMessageSenderId': senderId,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update chat: $e');
    }
  }

  Future<void> markMessagesAsRead(String chatId) async {
    if (currentUserId == null) return;

    try {
      await _chats.doc(chatId).update({
        'unreadCount.$currentUserId': 0,
      });
    } catch (e) {
      throw Exception('Failed to mark as read: $e');
    }
  }

  Future<void> incrementUnreadCount(String chatId, String userId) async {
    try {
      await _chats.doc(chatId).update({
        'unreadCount.$userId': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment unread count: $e');
    }
  }

  Future<void> deleteChat(String chatId) async {
    try {
      final messages = await _chats
          .doc(chatId)
          .collection('messages')
          .get();
      for (var doc in messages.docs) {
        await doc.reference.delete();
      }
      await _chats.doc(chatId).delete();
    } catch (e) {
      throw Exception('Failed to delete chat: $e');
    }
  }

  Future<List<UserModel>> searchUsers(String query) async {
    if (query.isEmpty) return [];

    try {
      final snapshot = await _users
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: query + '\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .where((user) => user.uid != currentUserId)
          .toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  Future<void> updateTypingStatus(String chatId, bool isTyping) async {
    if (currentUserId == null) return;

    try {
      await _chats.doc(chatId).update({
        'typingUsers.$currentUserId': isTyping ? FieldValue.serverTimestamp() : FieldValue.delete(),
      });
    } catch (e) {
      // Ignore typing errors
      // to avoid disrupting chat flow
    }
  }
}
