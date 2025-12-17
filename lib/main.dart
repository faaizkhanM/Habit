import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/habit_provider.dart';

import 'modules/splash/screens/splash_screen.dart';
import 'modules/onboarding/screens/welcome_screen.dart';
import 'modules/dashboard/screens/dashboard_screen.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:projectapp/data/models/habit.dart';
import 'package:projectapp/data/models/user_profile.dart';
import 'package:projectapp/data/models/habit_log.dart';
import 'package:projectapp/data/models/settings.dart';
import 'package:projectapp/data/models/reward.dart';
import 'package:projectapp/data/services/habit_service.dart';
import 'package:projectapp/data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(HabitLogAdapter());
  Hive.registerAdapter(SettingsAdapter());
  Hive.registerAdapter(RewardAdapter());
  
  // Open Boxes
  await Hive.openBox<Habit>('habits');
  await Hive.openBox<UserProfile>('user_profile');
  await Hive.openBox<HabitLog>('habit_logs');
  await Hive.openBox<Settings>('settings');
  
  final habitService = HabitService();
  await NotificationService().init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HabitProvider(habitService)),
      ],
      child: const HabitApp(),
    ),
  );
}

class HabitApp extends StatelessWidget {
  const HabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
