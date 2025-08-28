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
      participantIds: const ['user1', 'user2'],
      participantNames: const {
        'user1': 'You',
        'user2': 'John Doe',
      },
      lastMessage: 'Hey! How are you doing?',
      lastMessageSenderId: 'user2',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: const {'user1': 2, 'user2': 0},
      isGroup: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ChatModel(
      id: '2',
      participantIds: const ['user1', 'user2', 'user3'],
      participantNames: const {
        'user1': 'You',
        'user2': 'Alice',
        'user3': 'Bob',
      },
      lastMessage: 'Check out this new package!',
      lastMessageSenderId: 'user3',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
      unreadCount: const {'user1': 0, 'user2': 0, 'user3': 0},
      isGroup: true,
      groupName: 'Flutter Developers',
      groupImageUrl: null,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ChatModel(
      id: '3',
      participantIds: const ['user1', 'user4'],
      participantNames: const {
        'user1': 'You',
        'user4': 'Sarah Wilson',
      },
      lastMessage: 'Thanks for the help yesterday',
      lastMessageSenderId: 'user4',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: const {'user1': 1, 'user4': 0},
      isGroup: false,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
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
