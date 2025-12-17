import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../data/models/user_profile.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded rewards for now, later fetch from Hive box 'rewards'
    final rewards = [
      {'title': 'Watch a Movie', 'cost': 20.0, 'icon': '🎬'},
      {'title': 'Eat some Pizza', 'cost': 15.0, 'icon': '🍕'},
      {'title': '1 Hour Gaming', 'cost': 10.0, 'icon': '🎮'},
      {'title': 'Buy a Book', 'cost': 30.0, 'icon': '📚'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Rewards Shop", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
        builder: (context, Box<UserProfile> box, _) {
          final user = box.values.firstOrNull;
          if (user == null) return const SizedBox.shrink();

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                color: Theme.of(context).cardColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.amber, size: 32),
                    const SizedBox(width: 12),
                    Text(
                      user.gold.toStringAsFixed(1),
                      style: GoogleFonts.spaceMono(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: rewards.length,
                  itemBuilder: (context, index) {
                    final reward = rewards[index];
                    final canAfford = user.gold >= (reward['cost'] as double);

                    return ListTile(
                      leading: Text(reward['icon'] as String, style: const TextStyle(fontSize: 24)),
                      title: Text(reward['title'] as String, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: canAfford ? Colors.amber : Colors.grey,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${reward['cost']} G",
                          style: GoogleFonts.spaceMono(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onTap: () {
                         if (canAfford) {
                            user.gold -= (reward['cost'] as double);
                            user.save();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Bought ${reward['title']}!")),
                            );
                         } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Not enough gold!")),
                            );
                         }
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
