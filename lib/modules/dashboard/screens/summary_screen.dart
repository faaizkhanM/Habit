import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:projectapp/data/models/user_profile.dart';
import 'package:projectapp/data/providers/habit_provider.dart';
import 'package:projectapp/modules/dashboard/widgets/weekly_progress_chart.dart';
import 'package:projectapp/modules/dashboard/widgets/habit_heatmap.dart';
import 'package:projectapp/data/models/settings.dart';
import 'package:projectapp/core/constants/app_strings.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.get('summary', Hive.box<Settings>('settings').get('current')?.languageCode ?? 'en'),
          style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: textTheme.titleLarge?.color),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header showing "Mediocrity Report" or similar
            Center(
              child: Column(
                children: [
                  Text(
                    AppStrings.get('performance_review', Hive.box<Settings>('settings').get('current')?.languageCode ?? 'en'),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      letterSpacing: 2.0,
                      color: textTheme.bodySmall?.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.get('you_doing_okay', Hive.box<Settings>('settings').get('current')?.languageCode ?? 'en'),
                    style: GoogleFonts.spaceMono(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            
            // 2. User Stats Grid
            ValueListenableBuilder(
              valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
              builder: (context, Box<UserProfile> box, _) {
                final user = box.values.firstOrNull;
                final settings = Hive.box<Settings>('settings').get('current') ?? Settings();
                final lang = settings.languageCode;
                
                if (user == null) return const SizedBox.shrink();
                
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard(context, "Level", "${user.level}", Icons.bolt, Colors.amber),
                    _buildStatCard(context, "Gold", user.gold.toStringAsFixed(0), Icons.monetization_on, Colors.yellow),
                    _buildStatCard(context, "XP", "${user.xp.toInt()}", Icons.star, Colors.purpleAccent),
                    _buildStatCard(context, "Health", "${user.hp.toInt()}/${user.maxHp.toInt()}", Icons.favorite, Colors.redAccent),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            // 2.5 Heatmap
            const HabitHeatMap(),
            const SizedBox(height: 24),

            // 3. Chart

             Text(
              AppStrings.get('activity_log', Hive.box<Settings>('settings').get('current')?.languageCode ?? 'en'),
              style: GoogleFonts.spaceMono(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 12),
            const WeeklyProgressChart(),
            const SizedBox(height: 8),
            Center(
              child: Text(
                "* Data may be fabricated to boost morale.",
                style: GoogleFonts.inter(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color, fontStyle: FontStyle.italic),
              ),
            ),

            const SizedBox(height: 24),

            // 4. Habit Analysis (Longest Streak vs Neglected)
            Consumer<HabitProvider>(
              builder: (context, provider, child) {
                if (provider.habits.isEmpty) return const SizedBox.shrink();
                
                final sortedByStreak = List.of(provider.habits)..sort((a, b) => b.streak.compareTo(a.streak));
                final bestHabit = sortedByStreak.first;
                final worstHabit = sortedByStreak.last;
                final lang = Hive.box<Settings>('settings').get('current')?.languageCode ?? 'en';

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        AppStrings.get('analysis', lang),
                        style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      _buildAnalysisRow(context, AppStrings.get('obsession', lang), bestHabit.title, "${bestHabit.streak} ${AppStrings.get('streak', lang)}", Colors.green),
                      if (bestHabit != worstHabit) ...[
                        const Divider(height: 24, color: Colors.white12),
                        _buildAnalysisRow(context, AppStrings.get('neglected', lang), worstHabit.title, "${worstHabit.streak} ${AppStrings.get('streak', lang)}", Colors.redAccent),
                      ],
                    ],
                  ),
                );
              },
            ),
             const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.spaceMono(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textTheme.bodyLarge?.color,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisRow(BuildContext context, String label, String value, String subValue, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
              Text(
                subValue,
                style: GoogleFonts.inter(color: color, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
