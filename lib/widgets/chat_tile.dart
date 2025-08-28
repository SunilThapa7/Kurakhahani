import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../utils/constants.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback onTap;

  const ChatTile({
    Key? key,
    required this.chat,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        radius: 25,
        backgroundColor: AppColors.primary,
        backgroundImage: chat.groupImage != null
            ? NetworkImage(chat.groupImage!)
            : null,
        child: chat.groupImage == null
            ? Text(
                chat.name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 18),
              )
            : null,
      ),
      title: Text(
        chat.name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Row(
        children: [
          if (chat.isGroup) const Icon(Icons.group, size: 16, color: Colors.grey),
          if (chat.isGroup) const SizedBox(width: 4),
          Expanded(
            child: Text(
              chat.lastMessage,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.subtitleStyle,
            ),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatTime(chat.timestamp),
            style: TextStyle(
              fontSize: 12,
              color: chat.unreadCount > 0 ? AppColors.secondary : Colors.grey,
            ),
          ),
          if (chat.unreadCount > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: Text(
                chat.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}
