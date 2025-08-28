class MentionUtils {
  static List<String> extractMentions(String text) {
    final regex = RegExp(r'@([A-Za-z0-9_\.]+)');
    return regex.allMatches(text).map((m) => m.group(1)!).toList();
  }
}
