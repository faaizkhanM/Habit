import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/providers/habit_provider.dart';
import '../../../core/utils/roast_helper.dart';
import '../widgets/habit_tile.dart';
import '../widgets/weekly_progress_chart.dart';
import '../widgets/running_snackbar.dart';
import '../widgets/habit_fitness_vinyl_stack.dart';
import '../widgets/habit_fitness_vinyl_stack.dart';
import '../../habits/screens/add_edit_habit_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../widgets/rpg_header.dart';
import '../../habits/screens/habit_detail_screen.dart';
import '../widgets/walking_stats_card.dart';
import 'rewards_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Roast",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).primaryColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            RoastHelper.getDailyRoast(),
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w300,
                              height: 1.3,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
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
                          return HabitTile(
                            habit: habits[index],
                            onTap: () {
                              habitProvider.toggleHabit(habits[index].id);
                              // Show running snackbar regardless of status
                              ScaffoldMessenger.of(context).clearSnackBars(); // Clear previous to prevent stacking
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: RunningSnackBar(
                                    message: RoastHelper.getRunningQuote(),
                                    onUndo: () => habitProvider.toggleHabit(habits[index].id),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Colors.transparent,
                                  elevation: 0,
                                  duration: const Duration(seconds: 2), // Shorter duration for frequent toggles
                                ),
                              );
                            },
                            onLongPress: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HabitDetailScreen(habit: habits[index]),
                                ),
                              ).then((_) {
                                // Trigger rebuild if returned
                                habitProvider.notifyListeners(); 
                              });
                            },
                          );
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
