import 'package:flutter/material.dart';
import '../models/community_post.dart';

class CommunityProvider with ChangeNotifier {
  final List<CommunityPost> _posts = [
    CommunityPost(
      id: '1',
      nickname: "Sleepy Panda",
      avatarEmoji: "🐼",
      content: "I completed my habit 5 days in a row. I don't know who I am anymore.",
      mood: "😨",
      timeAgo: "2h ago",
      tag: "Win",
      reactions: {'👏': 12, '🤡': 2},
    ),
    CommunityPost(
      id: '2',
      nickname: "Trying Turtle",
      avatarEmoji: "🐢",
      content: "I failed today. Again. The bed was too warm.",
      mood: "😭",
      timeAgo: "4h ago",
      tag: "Struggle",
      reactions: {'🫂': 8, '😭': 20},
    ),
     CommunityPost(
      id: '3',
      nickname: "Caffeinated Squirrel",
      avatarEmoji: "🐿️",
      content: "How do you guys stay consistent? Asking for a friend (me).",
      mood: "🤔",
      timeAgo: "6h ago",
      tag: "Question",
      reactions: {'🤡': 5, '🫂': 3},
    ),
  ];

  List<CommunityPost> get posts => List.unmodifiable(_posts);

  void addPost(String text, String mood) {
    _posts.insert(0, CommunityPost(
      id: DateTime.now().toString(),
      nickname: "You (Anon)¹",
      avatarEmoji: "👻",
      content: text,
      mood: mood,
      timeAgo: "Just now",
      tag: "Confession",
      reactions: {},
    ));
    notifyListeners();
  }
}
