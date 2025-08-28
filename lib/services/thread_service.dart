import 'package:cloud_firestore/cloud_firestore.dart';

class ThreadService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Creates a thread document under a message
  Future<String> createThread({
    required String chatId,
    required String parentMessageId,
    required Map<String, dynamic> threadData,
    bool isGroup = false,
  }) async {
    final collection = isGroup ? 'groups' : 'chats';
    final ref = _firestore
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .doc(parentMessageId)
        .collection('threads');

    final doc = await ref.add({...threadData, 'createdAt': FieldValue.serverTimestamp()});
    return doc.id;
  }

  // Stream thread messages for a parent message
  Stream<QuerySnapshot<Map<String, dynamic>>> threadMessages({
    required String chatId,
    required String parentMessageId,
    bool isGroup = false,
  }) {
    final collection = isGroup ? 'groups' : 'chats';
    return _firestore
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .doc(parentMessageId)
        .collection('threads')
        .orderBy('createdAt')
        .snapshots();
  }
}
