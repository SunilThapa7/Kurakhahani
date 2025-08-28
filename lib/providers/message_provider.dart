import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';
import '../services/media_service.dart';

class MessageProvider with ChangeNotifier {
  final MessageService _messageService = MessageService();
  final MediaService _mediaService = MediaService();

  List<MessageModel> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;
  String? _currentChatId;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  void initializeChat(String chatId) {
    if (_currentChatId != chatId) {
      _currentChatId = chatId;
      _messages.clear();

      _messageService.getChatMessages(chatId).listen(
        (messages) {
          _messages = messages;
          notifyListeners();
        },
        onError: (error) {
          _errorMessage = error.toString();
          notifyListeners();
        },
      );
    }
  }

  Future<void> sendTextMessage(String content, {String? replyToId}) async {
    if (_currentChatId == null || content.trim().isEmpty) return;

    try {
      _setSending(true);
      _clearError();

      await _messageService.sendTextMessage(
        chatId: _currentChatId!,
        content: content.trim(),
        replyToMessageId: replyToId,
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setSending(false);
    }
  }

  Future<void> sendImageMessage(XFile imageFile, {String? caption}) async {
    if (_currentChatId == null) return;

    try {
      _setSending(true);
      _clearError();

      final mediaUrl = await _mediaService.uploadImage(imageFile);

      await _messageService.sendMediaMessage(
        chatId: _currentChatId!,
        content: caption ?? '',
        type: MessageType.image,
        mediaUrl: mediaUrl,
        mediaName: imageFile.name,
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setSending(false);
    }
  }

  Future<void> sendFileMessage(PlatformFile file, {String? caption}) async {
    if (_currentChatId == null) return;

    try {
      _setSending(true);
      _clearError();

      final mediaUrl = await _mediaService.uploadFile(file);

      await _messageService.sendMediaMessage(
        chatId: _currentChatId!,
        content: caption ?? '',
        type: MessageType.file,
        mediaUrl: mediaUrl,
        mediaName: file.name,
        mediaSize: file.size,
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setSending(false);
    }
  }

  void _setSending(bool value) {
    _isSending = value;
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
