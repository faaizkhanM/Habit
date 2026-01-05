import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:projectapp/data/providers/habit_provider.dart';
import 'package:projectapp/data/models/habit.dart';
import 'package:projectapp/modules/habits/widgets/habit_gallery_folder.dart';
import 'package:projectapp/modules/habits/data/suggested_habits.dart';
import 'package:projectapp/modules/dashboard/widgets/habit_tile.dart';
import 'package:projectapp/modules/habits/screens/habit_detail_screen.dart';

class HabitsListScreen extends StatefulWidget {
  const HabitsListScreen({super.key});

  @override
  State<HabitsListScreen> createState() => _HabitsListScreenState();
}

class _HabitsListScreenState extends State<HabitsListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("All Habits", style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
      ),
      body: CustomScrollView(
        slivers: [
          // 1. Habit Gallery Folder
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: HabitGalleryFolder(
                label: "Starter Pack",
                child: _buildGalleryContent(context),
              ),
            ),
          ),

          // 2. "Your Habits" Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Text(
                "Your Habits",
                style: GoogleFonts.spaceMono(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold,
                  color: Colors.white70
                ),
              ),
            ),
          ),

          // 3. Habits List
          Consumer<HabitProvider>(
            builder: (context, provider, child) {
              final habits = provider.habits;
              
              if (habits.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48.0),
                      child: Text(
                        "No habits yet. Open the gallery above!",
                        style: GoogleFonts.inter(color: Colors.white30),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final habit = habits[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                      child: HabitTile(
                        habit: habit,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => HabitDetailScreen(habit: habit)),
                          );
                        },
                      ),
                    );
                  },
                  childCount: habits.length,
                ),
              );
            },
          ),
          
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)), // Space for bottom nav/FAB
        ],
      ),
    );
  }

  Widget _buildGalleryContent(BuildContext context) {
    // Horizontal list of suggested habits
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      itemCount: SuggestedHabits.starterPack.length,
      itemBuilder: (context, index) {
        final suggestion = SuggestedHabits.starterPack[index];
        final color = Color(int.parse(suggestion.colorHex, radix: 16));
        final iconData = IconData(int.parse(suggestion.icon), fontFamily: 'MaterialIcons');
        
        return Container(
          width: 160,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                suggestion.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                suggestion.description,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  // Add habit logic
                  context.read<HabitProvider>().addHabit(suggestion.title, suggestion.description);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Added ${suggestion.title}!")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Add"),
              )
            ],
          ),
        );
      },
    );
  }
}
