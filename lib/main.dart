import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/habit_provider.dart';
import 'data/providers/reward_provider.dart';
import 'data/providers/global_effects_provider.dart';
import 'data/providers/fitness_provider.dart';
import 'data/providers/community_provider.dart';

import 'core/widgets/global_effects_wrapper.dart';
import 'modules/splash/screens/splash_screen.dart';
import 'modules/onboarding/screens/welcome_screen.dart';
import 'modules/dashboard/screens/dashboard_screen.dart';
import 'modules/dashboard/screens/main_scaffold.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:projectapp/data/models/habit.dart';
import 'package:projectapp/data/models/user_profile.dart';
import 'package:projectapp/data/models/habit_log.dart';
import 'package:projectapp/data/models/settings.dart';
import 'package:projectapp/data/models/reward.dart';
import 'package:projectapp/data/services/habit_service.dart';
import 'package:projectapp/data/services/notification_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://adqbfcukjumfvdpwdqgs.supabase.co',
    anonKey: 'sb_publishable_ehu8HBwDUEvN7qCRNUJ0RQ_MatO2vrH',
  );
  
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
        ChangeNotifierProvider(create: (_) => GlobalEffectsProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider(habitService)),
        ChangeNotifierProvider(create: (_) => RewardProvider()),
        ChangeNotifierProvider(create: (_) => FitnessProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
      ],
      child: const HabitApp(),
    ),
  );
}

class HabitApp extends StatelessWidget {
  const HabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Settings>('settings').listenable(),
      builder: (context, Box<Settings> box, _) {
        final settings = box.get('current') ?? Settings();
        return MaterialApp(
          title: 'Habit',
          debugShowCheckedModeBanner: false,
          theme: settings.isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
          builder: (context, child) {
            return GlobalEffectsWrapper(child: child!);
          },
          home: const SplashScreen(),
          routes: {
            '/welcome': (context) => const WelcomeScreen(),
            '/dashboard': (context) => const MainScaffold(),
          },
        );
      },
    );
  }
}
