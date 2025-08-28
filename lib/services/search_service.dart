import 'package:cloud_firestore/cloud_firestore.dart';

class SearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Basic message search within a chat
  Future<List<Map<String, dynamic>>> searchMessages({
    required String chatId,
    required String query,
    bool isGroup = false,
    int limit = 50,
  }) async {
    if (query.trim().isEmpty) return [];
    final collection = isGroup ? 'groups' : 'chats';

    final snap = await _firestore
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .where('content', isGreaterThanOrEqualTo: query)
        .where('content', isLessThanOrEqualTo: '$query\uf8ff')
        .orderBy('content')
        .limit(limit)
        .get();

    return snap.docs.map((d) => d.data()).toList();
  }
}
