import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../data/providers/reward_provider.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/models/badge_model.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Rewards & Badges",
            style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            indicatorColor: Theme.of(context).primaryColor,
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor: Colors.grey,
            labelStyle: GoogleFonts.spaceMono(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: "Unlocked"),
              Tab(text: "Shop"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () => _showAddRewardDialog(context),
        ),
        body: ValueListenableBuilder(
          valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
          builder: (context, Box<UserProfile> box, _) {
            final user = box.values.firstOrNull;
            if (user == null) {
              return const Center(child: Text("No User Profile Found"));
            }

            // Define Badges with logic
            final badges = _getBadges(user);
            final unlockedBadges = badges.where((b) => b.isUnlocked).toList();
            final lockedBadges = badges.where((b) => !b.isUnlocked).toList();

            return TabBarView(
              children: [
                _buildUnlockedTab(context, user, unlockedBadges),
                _buildAvailableTab(context, user, lockedBadges),
              ],
            );
          },
        ),
      ),
    );
  }

  List<BadgeItem> _getBadges(UserProfile user) {
    // Logic for "Low merit" badges
    return [
      BadgeItem(
        id: 'green_starter',
        title: 'Participation Trophy',
        description: 'Congrats you achieved something in your life',
        icon: Icons.emoji_events_outlined,
        color: Colors.deepPurpleAccent,
        isUnlocked: true, // "Bare minimum"
      ),
      BadgeItem(
        id: 'eco_buddy',
        title: 'Overachiever',
        description: 'Wow, 15 points? Don\'t spend it all in one place.',
        icon: Icons.auto_awesome,
        color: Colors.purple,
        isUnlocked: user.xp >= 15 || user.gold >= 15,
      ),
      BadgeItem(
        id: 'consistency_king',
        title: 'Obsessed',
        description: 'Login 3 days in a row? Get a hobby.',
        icon: Icons.lock_clock,
        color: Colors.deepPurple,
        isUnlocked: false, // Placeholder
      ),
      BadgeItem(
        id: 'night_owl',
        title: 'Vampire',
        description: 'Go to sleep, it\'s past your bedtime.',
        icon: Icons.nights_stay,
        color: Colors.indigo, // Keeping dark blue-ish for night, close enough
        isUnlocked: false,
      ),
    ];
  }

  Widget _buildUnlockedTab(BuildContext context, UserProfile user, List<BadgeItem> badges) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.star, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total Points",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          user.xp.toInt().toString(), // Using XP as points
                          style: GoogleFonts.spaceMono(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  "${badges.length} badges",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Unlocked Badges (${badges.length})",
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 16),
          // Badge Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: badges.length,
            itemBuilder: (context, index) {
              final badge = badges[index];
              return Container(
                decoration: BoxDecoration(
                  color: badge.color.withValues(alpha: 0.8), // Card color
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(badge.icon, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      badge.title,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      color: Colors.black.withValues(alpha: 0.5),
                        child: Text(
                        badge.description,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableTab(BuildContext context, UserProfile user, List<BadgeItem> lockedBadges) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lockedBadges.isNotEmpty) ...[
            Text("Locked Badges", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...lockedBadges.map((badge) => Card(
              child: ListTile(
                leading: Icon(badge.icon, color: Colors.grey),
                title: Text(badge.title, style: const TextStyle(color: Colors.grey)),
                subtitle: Text("Locked", style: TextStyle(color: Colors.grey[600])),
              ),
            )),
            const SizedBox(height: 24),
          ],
          
          Text("Custom Rewards Shop", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          
          Consumer<RewardProvider>(
            builder: (context, provider, _) {
              if (provider.rewards.isEmpty) {
                return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text("No rewards added yet. Create one!", style: TextStyle(color: Colors.grey[600])))
                );
              }
              
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.rewards.length,
                itemBuilder: (context, index) {
                  final reward = provider.rewards[index];
                  final canAfford = user.gold >= reward.cost;
                  
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.transparent, 
                        child: Text(reward.icon, style: const TextStyle(fontSize: 24))
                      ),
                      title: Text(reward.title),
                      subtitle: Text("${reward.cost.toInt()} Gold"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                            onPressed: () => provider.deleteReward(reward.id),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: canAfford ? Colors.amber : Colors.grey,
                              foregroundColor: Colors.black,
                            ),
                            onPressed: () async {
                               if (canAfford) {
                                  final success = await provider.buyReward(reward);
                                  if (success) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Redeemed '${reward.title}'! Enjoy.")),
                                      );
                                  }
                               } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Not enough gold! Work harder.")),
                                  );
                               }
                            },
                            child: const Text("Buy"),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAddRewardDialog(BuildContext context) {
    final titleController = TextEditingController();
    final costController = TextEditingController();
    String selectedIcon = '🎁';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add Custom Reward", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title (e.g. Cheat Meal)"),
            ),
            TextField(
              controller: costController,
              decoration: const InputDecoration(labelText: "Cost (Gold)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const Text("Icon: 🎁 (Default for now)"), 
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text;
              final cost = double.tryParse(costController.text);
              
              if (title.isNotEmpty && cost != null) {
                Provider.of<RewardProvider>(context, listen: false).addReward(title, cost, selectedIcon);
                Navigator.pop(context);
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }
}
