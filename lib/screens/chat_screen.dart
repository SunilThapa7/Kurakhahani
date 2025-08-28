import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../utils/constants.dart';

class ChatScreen extends StatefulWidget {
  final ChatModel chat;

  const ChatScreen({Key? key, required this.chat}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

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
              child: Text(
                widget.chat.name[0].toUpperCase(),
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chat.name,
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
          // Messages area (placeholder)
          Expanded(
            child: Container(
              color: AppColors.background.withOpacity(0.3),
              // TODO: Add chat background image asset later
              child: Center(
                child: Text(
                  '💬 Messages will appear here\n\n(Coming in Week 2!)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          ),

          // Message input area
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.emoji_emotions_outlined),
                  onPressed: () {}, // TODO: Implement emoji picker
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () {}, // TODO: Implement file attachment
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: () {}, // TODO: Implement camera
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: AppColors.secondary),
                  onPressed: () {
                    if (_messageController.text.isNotEmpty) {
                      // TODO: Implement send message
                      // ignore: avoid_print
                      print('Sending: ${_messageController.text}');
                      _messageController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}
