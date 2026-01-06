class CommunityPost {
  final String id;
  final String nickname;
  final String avatarEmoji;
  final String content;
  final String mood;
  final String timeAgo;
  final String tag; // "Struggle", "Win", "Question"
  final Map<String, int> reactions;

  CommunityPost({
    required this.id,
    required this.nickname,
    required this.avatarEmoji,
    required this.content,
    required this.mood,
    required this.timeAgo,
    required this.tag,
    required this.reactions,
  });
}

class ChallengeItem {
  final String title;
  final String description;
  final int participants;
  final double progress;
  bool isJoined;

  ChallengeItem(this.title, this.description, this.participants, this.progress, {this.isJoined = false});
}
