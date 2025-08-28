import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_model.dart';
import '../utils/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/message_provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat/message_bubble.dart';
import '../widgets/chat/message_input.dart';

class ChatScreen extends StatefulWidget {
  final ChatModel chat;

  const ChatScreen({Key? key, required this.chat}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Initialize message stream for this chat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessageProvider>().initializeChat(widget.chat.id);
      // Mark messages as read when opening the chat
      context.read<ChatProvider>().markAsRead(widget.chat.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Builder(builder: (context) {
                final currentUserId = context.read<AuthProvider>().user?.uid ?? '';
                final displayName = widget.chat.isGroup
                    ? (widget.chat.groupName ?? 'Group')
                    : widget.chat.getOtherParticipantName(currentUserId);
                final letter = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
                return Text(
                  letter,
                  style: const TextStyle(color: AppColors.primary),
                );
              }),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (() {
                      final currentUserId = context.read<AuthProvider>().user?.uid ?? '';
                      return widget.chat.isGroup
                          ? (widget.chat.groupName ?? 'Group')
                          : widget.chat.getOtherParticipantName(currentUserId);
                    })(),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    widget.chat.isGroup
                        ? '${widget.chat.participantIds.length} members'
                        : 'Online',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () {}, // TODO: Implement video call
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () {}, // TODO: Implement voice call
          ),
          PopupMenuButton(
            itemBuilder: (context) => const [
              PopupMenuItem(child: Text('View Contact'), value: 'view'),
              PopupMenuItem(child: Text('Media'), value: 'media'),
              PopupMenuItem(child: Text('Search'), value: 'search'),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages area
          Expanded(
            child: Container(
              color: AppColors.background.withOpacity(0.3),
              child: Consumer2<MessageProvider, AuthProvider>(
                builder: (context, msgProv, auth, _) {
                  final messages = msgProv.messages;
                  final currentUserId = auth.user?.uid ?? '';

                  if (msgProv.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (messages.isEmpty) {
                    return Center(
                      child: Text(
                        'Start the conversation',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return Align(
                        alignment: message.isFromCurrentUser(currentUserId)
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: MessageBubble(
                          message: message,
                          isFromCurrentUser:
                              message.isFromCurrentUser(currentUserId),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Message input area
          Consumer<MessageProvider>(
            builder: (context, msgProv, _) {
              return MessageInput(
                onSendText: (text) async {
                  await msgProv.sendTextMessage(text);
                  // Optionally scroll to bottom
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                  );
                },
                onSendFile: (file) async {
                  await msgProv.sendFileMessage(file);
                },
                onSendImage: (image) async {
                  await msgProv.sendImageMessage(image);
                },
                onStartTyping: () {
                  context
                      .read<ChatProvider>()
                      .updateTypingStatus(widget.chat.id, true);
                },
                onStopTyping: () {
                  context
                      .read<ChatProvider>()
                      .updateTypingStatus(widget.chat.id, false);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
