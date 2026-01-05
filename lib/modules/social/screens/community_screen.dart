import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/habit.dart';
import '../../../data/providers/habit_provider.dart';
import 'dart:math';

// Models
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

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  // Mock Data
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

  final List<ChallengeItem> _challenges = [
    ChallengeItem("Drink Water", "Hydrate or diedrate. It's harder than it sounds.", 1240, 0.7),
    ChallengeItem("Sleep Before 12", "The impossible mission.", 850, 0.3),
    ChallengeItem("Touch Grass", "Go outside. Once.", 420, 0.1),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addPost(String text, String mood) {
    setState(() {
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
    });
  }

  void _showCreatePostModal() {
    String selectedMood = "😐";
    final textController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Confess your productivity sins...", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "What happened today?",
                  hintStyle: GoogleFonts.inter(color: Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
              const SizedBox(height: 16),
              Text("Current Mood:", style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ["😐", "😭", "😤", "😌", "😎"].map((mood) {
                  final isSelected = selectedMood == mood;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedMood = mood),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? Theme.of(context).primaryColor.withValues(alpha: 0.3) : Colors.transparent,
                        shape: BoxShape.circle,
                        border: isSelected ? Border.all(color: Theme.of(context).primaryColor) : null,
                      ),
                      child: Text(mood, style: const TextStyle(fontSize: 28)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    if (textController.text.isNotEmpty) {
                      _addPost(textController.text, selectedMood);
                      Navigator.pop(context);
                    }
                  },
                  child: Text("Post (Anonymously)", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            title: Text("The Community", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
            centerTitle: false,
            pinned: true,
            floating: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            bottom: TabBar(
              controller: _tabController,
              labelStyle: GoogleFonts.spaceMono(fontWeight: FontWeight.bold),
              unselectedLabelStyle: GoogleFonts.spaceMono(),
              indicatorColor: theme.primaryColor,
              labelColor: theme.primaryColor,
              tabs: const [
                Tab(text: "Feed"),
                Tab(text: "Challenges"),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildFeed(theme),
            _buildChallenges(theme),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreatePostModal,
        backgroundColor: theme.primaryColor,
        icon: const Icon(Icons.edit, color: Colors.black),
        label: Text("Confess", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Colors.black)),
      ),
    );
  }

  Widget _buildFeed(ThemeData theme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _posts.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.coffee, color: Colors.brown),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Welcome. Everyone here is trying. Barely.",
                    style: GoogleFonts.inter(fontStyle: FontStyle.italic, color: theme.textTheme.bodySmall?.color),
                  ),
                ),
              ],
            ),
          );
        }
        final post = _posts[index - 1];
        return _buildPostCard(post, theme);
      },
    );
  }

  Widget _buildPostCard(CommunityPost post, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: _getAvatarColor(post.nickname),
                child: Text(post.avatarEmoji),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      text: post.nickname,
                      style: GoogleFonts.inter(
                        color: theme.textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                         if (post.nickname.contains("Anon"))
                           TextSpan(text: "", style: GoogleFonts.inter(fontSize: 10, color: Colors.grey))
                      ]
                    ),
                  ),
                  Text(
                    "${post.timeAgo} • ${post.tag}",
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const Spacer(),
              Text(post.mood, style: const TextStyle(fontSize: 20)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.content,
            style: GoogleFonts.inter(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
          // Reactions
          Wrap(
            spacing: 8,
            children: post.reactions.entries.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Text("${entry.key} ${entry.value}", style: const TextStyle(fontSize: 12)),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.white.withValues(alpha: 0.05)),
          Center(
             child: Text("We're proud. Shocked, but proud.", style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.withValues(alpha: 0.5), fontStyle: FontStyle.italic)),
          ),
        ],
      ),
    );
  }

  Widget _buildChallenges(ThemeData theme) {
    return Consumer<HabitProvider>(
      builder: (context, habitProvider, child) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _challenges.length,
          itemBuilder: (context, index) {
            final challenge = _challenges[index];
            final isJoined = habitProvider.habits.any((h) => h.title == challenge.title && h.isActive);

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.cardColor,
                    theme.cardColor.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(challenge.title, style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, fontSize: 16)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text("Hard", style: GoogleFonts.inter(fontSize: 10, color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(challenge.description, style: GoogleFonts.inter(color: Colors.grey)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: challenge.progress,
                                backgroundColor: Colors.black12,
                                valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text("${challenge.participants} participants", style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: isJoined 
                          ? null 
                          : () {
                              final newHabit = Habit(
                                id: const Uuid().v4(),
                                title: challenge.title,
                                description: challenge.description,
                                createdAt: DateTime.now(),
                                colorHex: 'FF${theme.primaryColor.value.toRadixString(16).substring(2)}',
                                icon: '🏆',
                              );
                              habitProvider.addFullHabit(newHabit);
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Joined '${challenge.title}'. Added to Dashboard.", style: GoogleFonts.spaceMono())),
                              );
                            },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isJoined ? theme.disabledColor : theme.scaffoldBackgroundColor,
                          foregroundColor: isJoined ? Colors.black38 : theme.primaryColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: isJoined ? Colors.transparent : theme.primaryColor),
                        ),
                        child: Text(isJoined ? "Joined" : "Join"),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _getAvatarColor(String name) {
    final colors = [Colors.redAccent, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent];
    return colors[name.length % colors.length];
  }
}
