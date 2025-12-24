import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projectapp/modules/dashboard/screens/dashboard_screen.dart';
import 'package:projectapp/modules/dashboard/screens/rewards_screen.dart';
import 'package:projectapp/modules/settings/screens/settings_screen.dart';
import 'package:projectapp/modules/habits/screens/habits_list_screen.dart';
import 'package:projectapp/modules/dashboard/screens/summary_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:projectapp/data/models/settings.dart';
import 'package:projectapp/core/constants/app_strings.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const HabitsListScreen(), // Placeholder for now
    const SummaryScreen(),    // Placeholder for now
    const RewardsScreen(),
    const SettingsScreen(),   // Using Settings as Profile for now
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Settings>('settings').listenable(),
      builder: (context, Box<Settings> box, _) {
        final settings = box.get('current') ?? Settings();
        final lang = settings.languageCode;

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              selectedItemColor: Theme.of(context).primaryColor,
              unselectedItemColor: Colors.grey,
              selectedLabelStyle: GoogleFonts.spaceMono(fontSize: 10, fontWeight: FontWeight.bold),
              unselectedLabelStyle: GoogleFonts.spaceMono(fontSize: 10),
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined),
                  activeIcon: const Icon(Icons.home),
                  label: AppStrings.get('home', lang),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.spa_outlined),
                  activeIcon: const Icon(Icons.spa),
                  label: AppStrings.get('habits', lang),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.bar_chart_outlined),
                  activeIcon: const Icon(Icons.bar_chart),
                  label: AppStrings.get('summary', lang),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.emoji_events_outlined),
                  activeIcon: const Icon(Icons.emoji_events),
                  label: AppStrings.get('rewards', lang),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  activeIcon: const Icon(Icons.person),
                  label: AppStrings.get('profile', lang),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
