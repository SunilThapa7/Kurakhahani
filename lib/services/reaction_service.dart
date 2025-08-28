import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/message_reaction_model.dart';

class ReactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  Future<void> addReaction({
    required String chatId,
    required String messageId,
    required String emoji,
    bool isGroup = false,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final user = _auth.currentUser!;
      final reaction = MessageReactionModel(
        messageId: messageId,
        userId: currentUserId!,
        userName: user.displayName ?? 'Unknown',
        emoji: emoji,
        timestamp: DateTime.now(),
      );

      final messageRef = _getMessageRef(chatId, messageId, isGroup);

      await _firestore.runTransaction((transaction) async {
        final messageDoc = await transaction.get(messageRef);
        if (!messageDoc.exists) throw Exception('Message not found');

        final data = messageDoc.data() as Map<String, dynamic>;
        List<dynamic> reactions = data['reactions'] ?? [];

        reactions.removeWhere((r) => r['userId'] == currentUserId && r['emoji'] == emoji);
        reactions.add(reaction.toFirestore());

        transaction.update(messageRef, {'reactions': reactions});
      });
    } catch (e) {
      throw Exception('Failed to add reaction: $e');
    }
  }

  Future<void> removeReaction({
    required String chatId,
    required String messageId,
    required String emoji,
    bool isGroup = false,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final messageRef = _getMessageRef(chatId, messageId, isGroup);

      await _firestore.runTransaction((transaction) async {
        final messageDoc = await transaction.get(messageRef);
        if (!messageDoc.exists) throw Exception('Message not found');

        final data = messageDoc.data() as Map<String, dynamic>;
        List<dynamic> reactions = data['reactions'] ?? [];

        reactions.removeWhere((r) => r['userId'] == currentUserId && r['emoji'] == emoji);

        transaction.update(messageRef, {'reactions': reactions});
      });
    } catch (e) {
      throw Exception('Failed to remove reaction: $e');
    }
  }

  Future<void> toggleReaction({
    required String chatId,
    required String messageId,
    required String emoji,
    bool isGroup = false,
  }) async {
    if (currentUserId == null) throw Exception('User not authenticated');

    try {
      final messageRef = _getMessageRef(chatId, messageId, isGroup);

      await _firestore.runTransaction((transaction) async {
        final messageDoc = await transaction.get(messageRef);
        if (!messageDoc.exists) throw Exception('Message not found');

        final data = messageDoc.data() as Map<String, dynamic>;
        List<dynamic> reactions = data['reactions'] ?? [];

        final existingReactionIndex =
            reactions.indexWhere((r) => r['userId'] == currentUserId && r['emoji'] == emoji);

        if (existingReactionIndex != -1) {
          reactions.removeAt(existingReactionIndex);
        } else {
          final user = _auth.currentUser!;
          final reaction = MessageReactionModel(
            messageId: messageId,
            userId: currentUserId!,
            userName: user.displayName ?? 'Unknown',
            emoji: emoji,
            timestamp: DateTime.now(),
          );
          reactions.add(reaction.toFirestore());
        }

        transaction.update(messageRef, {'reactions': reactions});
      });
    } catch (e) {
      throw Exception('Failed to toggle reaction: $e');
    }
  }

  DocumentReference _getMessageRef(String chatId, String messageId, bool isGroup) {
    final collection = isGroup ? 'groups' : 'chats';
    return _firestore.collection(collection).doc(chatId).collection('messages').doc(messageId);
  }
}
