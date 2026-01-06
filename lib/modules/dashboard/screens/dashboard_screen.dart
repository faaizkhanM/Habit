import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../data/providers/habit_provider.dart';
import '../../../core/utils/roast_helper.dart';
import '../widgets/habit_tile.dart';
import '../widgets/daily_receipt_modal.dart';
import '../widgets/weekly_progress_chart.dart';
import '../widgets/running_snackbar.dart';
import '../widgets/habit_fitness_vinyl_stack.dart';
import '../widgets/habit_fitness_vinyl_stack.dart';
import '../../habits/screens/add_edit_habit_screen.dart';
import '../../habits/widgets/flip_habit_card.dart';
import '../../settings/screens/settings_screen.dart';
import '../widgets/rpg_header.dart';
import '../../habits/screens/habit_detail_screen.dart';
import '../widgets/walking_stats_card.dart';
import 'rewards_screen.dart';
import '../../social/screens/community_screen.dart';

import 'package:projectapp/data/models/settings.dart';
import 'package:projectapp/data/models/user_profile.dart';
import 'package:projectapp/modules/dashboard/widgets/onboarding_summary_modal.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runChecks());
  }

  Future<void> _runChecks() async {
    await _checkName();
    if (mounted) await _checkOnboardingSummary();
  }

  Future<void> _checkName() async {
    final box = await Hive.openBox<UserProfile>('user_profile');
    final user = box.values.firstOrNull;
    if (user != null && user.name == "Adventurer") {
      if (mounted) await _showNameDialog(context, user);
    }
  }

  Future<void> _showNameDialog(BuildContext context, UserProfile user) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1c1c1e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Who are you again?", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("I seem to have forgotten your name. Remind me so I can roast you properly.", style: GoogleFonts.inter(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Enter your name",
                hintStyle: TextStyle(color: Colors.white30),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00FF41))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                 // 1. Update Hive
                 user.name = controller.text.trim();
                 await user.save();
                 
                 // 2. Sync to Cloud (Lazy sync for now or import service)
                 // For now just save locally to unblock UI
                 
                 if(mounted) Navigator.pop(context);
              }
            },
            child: const Text("Confirm Identity", style: TextStyle(color: Color(0xFF00FF41), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _checkOnboardingSummary() async {
    final box = await Hive.openBox<Settings>('settings');
    final settings = box.get('current') ?? Settings();
    
    if (!settings.hasSeenOnboardingSummary) {
      if (!mounted) return;
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const OnboardingSummaryModal(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Consumer<HabitProvider>(
            builder: (context, habitProvider, child) {
              if (habitProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final habits = habitProvider.habits;

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    floating: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    centerTitle: false,
                    toolbarHeight: 80,
                    title: Text(
                      DateFormat('EEEE, d MMMM').format(DateTime.now()).toUpperCase(),
                      style: GoogleFonts.spaceMono(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).primaryColor,
                        letterSpacing: 2,
                      ),
                    ),
                    actions: [
                      // Receipt Button
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.receipt_long, size: 24),
                          onPressed: () {
                             showModalBottomSheet(
                               context: context,
                               isScrollControlled: true,
                               backgroundColor: Colors.transparent,
                               builder: (context) => const DailyReceiptModal(),
                             );
                          },
                        ),
                      ),
                      // Rewards and Settings moved to BottomNavBar
                      // Only Add button remains in the actions or move it to FAB?
                      // Keeping Add button here for now.
                      // Vinyl Info Button
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.forum_outlined, size: 24), // Community icon
                          onPressed: () {
                             Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const CommunityScreen()),
                            );
                          },
                        ),
                      ),
                      
                      // Vinyl Info Button
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.album, size: 24), // Vinyl icon
                          onPressed: () {
                             Navigator.of(context).push(PageRouteBuilder(
                               opaque: false,
                               pageBuilder: (_, __, ___) => HabitFitnessVinylStack(
                                 onClose: () => Navigator.pop(context),
                               ),
                             ));
                          },
                        ),
                      ),
                      
                      // Add Habit Button
                      Container(
                        margin: const EdgeInsets.only(right: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AddEditHabitScreen()),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SliverToBoxAdapter(
                    child: RpgHeader(),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: GestureDetector(
                        onTap: () {
                           setState(() {
                             // This triggers a rebuild, and RoastHelper.getDailyRoast() 
                             // should cycle or be random if implemented that way. 
                             // If getDailyRoast is static/cached, we might need a method to force refresh it 
                             // or just calling setState will re-invoke it if it returns random lines.
                             // Assuming RoastHelper returns a random string each call or we can simulate it.
                           });
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Center(
                              child: Text(
                                "Today's Roast (Tap to Shuffle)",
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                RoastHelper.getDailyRoast(),
                                key: ValueKey(DateTime.now().millisecondsSinceEpoch), // Force animation
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w300,
                                  height: 1.3,
                                  color: Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8.0),
                      child: const WeeklyProgressChart(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0.0),
                      child: const WalkingStatsCard(),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  if (habits.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: Text(
                            "Your life is as empty as this screen.\nAdd a habit.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.spaceMono(
                              fontSize: 16,
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      sliver: SliverMasonryGrid.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childCount: habits.length,
                        itemBuilder: (context, index) {
                          return FlipHabitCard(habit: habits[index]);
                        },
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)), // Space for snackbar
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}


