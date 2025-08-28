import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../widgets/chat_tile.dart';
import '../utils/constants.dart';
import 'chat_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  // Mock data - replace with Firebase data later
  final List<ChatModel> mockChats = [
    ChatModel(
      id: '1',
      name: 'John Doe',
      lastMessage: 'Hey! How are you doing?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      participantIds: ['user1', 'user2'],
    ),
    ChatModel(
      id: '2',
      name: 'Flutter Developers',
      lastMessage: 'Check out this new package!',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      unreadCount: 0,
      isGroup: true,
      participantIds: ['user1', 'user2', 'user3'],
    ),
    ChatModel(
      id: '3',
      name: 'Sarah Wilson',
      lastMessage: 'Thanks for the help yesterday',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 1,
      participantIds: ['user1', 'user4'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chats', style: AppStyles.titleStyle),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {}, // TODO: Implement search functionality
          ),
          PopupMenuButton(
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'new_group',
                child: Text('New Group'),
              ),
              PopupMenuItem(
                value: 'starred',
                child: Text('Starred Messages'),
              ),
            ],
            onSelected: (value) {}, // TODO: Handle menu actions
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: mockChats.length,
        itemBuilder: (context, index) {
          return ChatTile(
            chat: mockChats[index],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(chat: mockChats[index]),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // TODO: Navigate to new chat screen
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.chat),
      ),
    );
  }
}
