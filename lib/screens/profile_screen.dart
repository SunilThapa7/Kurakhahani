import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your Name',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    '+1 234 567 8900',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Available',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Profile Options
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Account'),
              subtitle: const Text('Security notifications, change number'),
              onTap: () {}, // TODO: Navigate to account settings
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Privacy'),
              subtitle: const Text('Block contacts, disappearing messages'),
              onTap: () {}, // TODO: Navigate to privacy settings
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Avatar'),
              subtitle: const Text('Create, edit, profile photo'),
              onTap: () {}, // TODO: Navigate to avatar settings
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Chats'),
              subtitle: const Text('Theme, wallpapers, chat history'),
              onTap: () {}, // TODO: Navigate to chat settings
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              subtitle: const Text('Message, group & call tones'),
              onTap: () {}, // TODO: Navigate to notification settings
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Storage and Data'),
              subtitle: const Text('Network usage, auto-download'),
              onTap: () {}, // TODO: Navigate to storage settings
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('Help'),
              subtitle: const Text('Help center, contact us, privacy policy'),
              onTap: () {}, // TODO: Navigate to help
            ),
          ],
        ),
      ),
    );
  }
}
