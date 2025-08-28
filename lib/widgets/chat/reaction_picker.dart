import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class ReactionPicker extends StatelessWidget {
  final Function(String) onEmojiSelected;
  final VoidCallback onClose;

  const ReactionPicker({
    Key? key,
    required this.onEmojiSelected,
    required this.onClose,
  }) : super(key: key);

  static const List<String> commonReactions = [
    '👍', '❤️', '😂', '😮', '😢', '🙏', '👏', '🔥', '🎉', '😍'
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...commonReactions.map((emoji) => _buildEmojiButton(emoji)).toList(),
          const SizedBox(width: 8),
          _buildMoreButton(context),
        ],
      ),
    );
  }

  Widget _buildEmojiButton(String emoji) {
    return GestureDetector(
      onTap: () {
        onEmojiSelected(emoji);
        onClose();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  Widget _buildMoreButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFullEmojiPicker(context),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          Icons.add,
          color: AppColors.primary,
          size: 20,
        ),
      ),
    );
  }

  void _showFullEmojiPicker(BuildContext context) {
    final moreEmojis = ['🤔', '😊', '👌', '💪', '🙌', '👀', '💯', '✨', '⭐', '🚀'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('More Reactions'),
        content: Wrap(
          children: moreEmojis
              .map(
                (emoji) => GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    onEmojiSelected(emoji);
                    onClose();
                  },
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.all(8),
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
