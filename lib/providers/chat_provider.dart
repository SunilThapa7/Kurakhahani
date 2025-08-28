import 'package:flutter/foundation.dart';
import '../models/chat_model.dart';
import '../models/user_model.dart';
import '../services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<ChatModel> _chats = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ChatModel> get chats => _chats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ChatProvider() {
    _initializeChats();
  }

  void _initializeChats() {
    _chatService.getUserChats().listen(
      (chats) {
        _chats = chats;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<String?> createChat(String userId, String userName) async {
    try {
      _setLoading(true);
      _clearError();
      final chatId = await _chatService.createOrGetChat(userId, userName);
      return chatId;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> markAsRead(String chatId) async {
    try {
      await _chatService.markMessagesAsRead(chatId);
    } catch (e) {
      // ignore
    }
  }

  Future<void> deleteChat(String chatId) async {
    try {
      _setLoading(true);
      await _chatService.deleteChat(chatId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<List<UserModel>> searchUsers(String query) async {
    try {
      return await _chatService.searchUsers(query);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  Future<void> updateTypingStatus(String chatId, bool isTyping) async {
    try {
      await _chatService.updateTypingStatus(chatId, isTyping);
    } catch (e) {
      // ignore
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
