import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_model.dart';
import '../utils/constants.dart';
import '../providers/auth_provider.dart';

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
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.user?.uid ?? '';
    final displayName = chat.isGroup
        ? (chat.groupName ?? 'Group')
        : chat.getOtherParticipantName(currentUserId);
    final avatarLetter = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
    final imageUrl = chat.groupImageUrl;
    final time = chat.lastMessageTime ?? chat.createdAt;
    final unread = chat.getUnreadCount(currentUserId);
    return ListTile(
      leading: CircleAvatar(
        radius: 25,
        backgroundColor: AppColors.primary,
        backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
        child: imageUrl == null
            ? Text(
                avatarLetter,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              )
            : null,
      ),
      title: Text(
        displayName,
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
              chat.lastMessage ?? '',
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
            _formatTime(time),
            style: TextStyle(
              fontSize: 12,
              color: unread > 0 ? AppColors.secondary : Colors.grey,
            ),
          ),
          if (unread > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: Text(
                unread.toString(),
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
