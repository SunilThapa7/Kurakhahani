class ChatModel {
  final String id;
  final String name;
  final String? groupImage;
  final String lastMessage;
  final DateTime timestamp;
  final int unreadCount;
  final bool isGroup;
  final List<String> participantIds;

  ChatModel({
    required this.id,
    required this.name,
    this.groupImage,
    required this.lastMessage,
    required this.timestamp,
    this.unreadCount = 0,
    this.isGroup = false,
    required this.participantIds,
  });
}
