import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../models/habit_log.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';
import '../services/roast_engine.dart';
import '../services/rpg_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HabitProvider with ChangeNotifier {
  final HabitService _habitService;
  List<Habit> _habits = [];
  bool _isLoading = true;

  HabitProvider(this._habitService) {
    _loadHabits();
  }

  List<Habit> get habits => _habits;
  bool get isLoading => _isLoading;

  Future<void> _loadHabits() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      final allHabits = _habitService.getHabits();
      
      if (user == null) {
        // Guest mode: Load habits with no userId
        _habits = allHabits.where((h) => h.userId == null).toList();
      } else {
        await _ensureProfileExists(user.id);
        
        // Logged in: Load user habits + any unclaimed legacy habits
        _habits = allHabits.where((h) => h.userId == user.id || h.userId == null).toList();
        
        // Auto-claim legacy habits
        for (var h in _habits) {
          if (h.userId == null) {
             final updated = Habit(
               id: h.id, title: h.title, description: h.description, createdAt: h.createdAt,
               isCompleted: h.isCompleted, lastCompleted: h.lastCompleted, streak: h.streak,
               icon: h.icon, colorHex: h.colorHex, frequency: h.frequency, reminderTime: h.reminderTime,
               difficulty: h.difficulty, isActive: h.isActive, userId: user.id
             );
             await _habitService.updateHabit(updated);
          }
        }
        
        await _checkDailyReset();
      }
    } catch (e) {
      debugPrint("Error loading habits: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _ensureProfileExists(String userId) async {
    final userBox = await Hive.openBox<UserProfile>('user_profile');
    
    // Check if profile exists for THIS userId
    final existingProfile = userBox.values.firstWhere((p) => p.userId == userId, orElse: () => 
      // Fallback: check legacy (no userId) and claim it?
      userBox.values.firstWhere((p) => true, orElse: () => 
         UserProfile(
           userId: userId, // Creates placeholder to be overwritten
           name: '', age: 0, sleepHours: 0, weightKg: 0, heightCm: 0, allergies: [], weakPoints: [], languageCode: 'en', createdAt: DateTime.now()
         )
      )
    );

    // If we found a profile but it has no userId, claim it?
    // Or if name is empty (placeholder), do nothing (waiting for onboarding).
    // The key here is just to ensure box isn't empty if we need it.
    // Actually, Onboarding creates the profile. We just need to load it.
  }

  // ... (Update other methods to include userId)

  Future<void> addHabit(String title, String description) async {
    final user = Supabase.instance.client.auth.currentUser;
    // Allow guest mode (user == null)

    final newHabit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      userId: user?.id,
    );
    _habits.add(newHabit);
    await _habitService.addHabit(newHabit);
    await _checkAndSchedule(newHabit);
    notifyListeners();
  }

  Future<void> addFullHabit(Habit habit) async {
    final user = Supabase.instance.client.auth.currentUser;
    // Allow guest mode (user == null)
    
    // Ensure userId is set to current user if logged in, otherwise null
    final habitWithUser = Habit(
      id: habit.id,
      title: habit.title,
      description: habit.description,
      createdAt: habit.createdAt,
      isCompleted: habit.isCompleted,
      lastCompleted: habit.lastCompleted,
      streak: habit.streak,
      icon: habit.icon,
      colorHex: habit.colorHex,
      frequency: habit.frequency,
      reminderTime: habit.reminderTime,
      difficulty: habit.difficulty,
      isActive: habit.isActive,
      userId: user?.id,
    );

    _habits.add(habitWithUser);
    await _habitService.addHabit(habitWithUser);
    await _checkAndSchedule(habitWithUser);
    notifyListeners();
  }
  
  // ... (Logic for toggleHabit etc needs to use getUser specific logs)
  
  Future<List<HabitLog>> getHabitLogs(String habitId) async {
    final user = Supabase.instance.client.auth.currentUser;
    final logBox = await Hive.openBox<HabitLog>('habit_logs');
    return logBox.values.where((log) => log.habitId == habitId && (log.userId == user?.id || log.userId == null)).toList();
  }
  
  // updateLogImage also needs userId ... 


  Future<void> _checkDailyReset() async {
    final settingsBox = await Hive.openBox('settings');
    final lastOpenDateStr = settingsBox.get('last_open_date');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastOpenDateStr != null) {
      final lastOpenDate = DateTime.parse(lastOpenDateStr);
      final lastOpenDay = DateTime(lastOpenDate.year, lastOpenDate.month, lastOpenDate.day);

      if (today.isAfter(lastOpenDay)) {
        // It's a new day (or multiple days later)
        final userBox = await Hive.openBox<UserProfile>('user_profile');
        final user = userBox.values.firstOrNull;

        for (var habit in _habits) {
          if (habit.frequency == 'daily') {
             // Check if missed yesterday (or since last open)
             // Simple logic: If it was NOT completed yesterday, take damage.
             // Issues: logic is tricky if skipped multiple days. 
             // Simplified: Check if isCompleted is false. If so, damage.
             // Then reset isCompleted = false.
             
             if (!habit.isCompleted && habit.createdAt.isBefore(today)) {
                // Apply Damage
                habit.streak = 0;
                await _habitService.updateHabit(habit);
                if (user != null) {
                  RpgService.processDamage(user, habit.difficulty);
                }
             } else if (habit.isCompleted) {
                // Reset for new day
                habit = Habit(
                  id: habit.id,
                  title: habit.title,
                  description: habit.description,
                  createdAt: habit.createdAt,
                  isCompleted: false, // RESET
                  lastCompleted: habit.lastCompleted,
                  streak: habit.streak,
                  icon: habit.icon,
                  colorHex: habit.colorHex,
                  frequency: habit.frequency,
                  reminderTime: habit.reminderTime,
                  difficulty: habit.difficulty,
                );
                await _habitService.updateHabit(habit);
                // Update local list
                final index = _habits.indexWhere((h) => h.id == habit.id);
                if (index != -1) _habits[index] = habit;
             }
          }
        }
      }
    }
    
    // Update last open date
    await settingsBox.put('last_open_date', today.toIso8601String());
  }


  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await _habitService.updateHabit(habit);
      await _checkAndSchedule(habit);
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String id) async {
    final habit = _habits.firstWhere((h) => h.id == id);
    _habits.removeWhere((h) => h.id == id);
    await _habitService.deleteHabit(id);
    await NotificationService().cancelReminder(habit);
    notifyListeners();
  }

  Future<void> _checkAndSchedule(Habit habit) async {
      final settingsBox = await Hive.openBox<dynamic>('settings'); 
      // Note: Settings object might be stored as dynamic or typed.
      // Safest is:
      final dynamic settings = settingsBox.get('current');
      bool enabled = true;
      if (settings != null) {
         // It's a Settings object
         enabled = settings.notificationsEnabled;
      }
      
      if (enabled) {
         await NotificationService().scheduleReminder(habit);
      } else {
         await NotificationService().cancelReminder(habit);
      }
  }

  Future<void> toggleHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      final isCompleting = !habit.isCompleted;
      
      final updatedHabit = Habit(
        id: habit.id,
        title: habit.title,
        description: habit.description,
        createdAt: habit.createdAt,
        isCompleted: isCompleting,
        lastCompleted: isCompleting ? DateTime.now() : habit.lastCompleted,
        streak: isCompleting ? habit.streak + 1 : (habit.streak > 0 ? habit.streak - 1 : 0),
        icon: habit.icon,
        colorHex: habit.colorHex,
        frequency: habit.frequency,
        reminderTime: habit.reminderTime,
        difficulty: habit.difficulty,
      );
      
      _habits[index] = updatedHabit;
      await _habitService.updateHabit(updatedHabit);

      // RPG Integration
      final userBox = await Hive.openBox<UserProfile>('user_profile');
      final user = userBox.values.firstOrNull;
      if (user != null) {
        if (isCompleting) {
          RpgService.processHabitCompletion(user, updatedHabit);
        } else {
          RpgService.processHabitUndo(user, updatedHabit);
        }
      }
      
      // Realtime Summary Logging
      final logBox = await Hive.openBox<HabitLog>('habit_logs');
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final userId = user?.userId; // RpgService loads userProfile which has userId, or use Supabase Auth
      final currentUserId = Supabase.instance.client.auth.currentUser?.id;

      if (isCompleting) {
         // Create log entry for today
         final logId = "${habit.id}_${today.millisecondsSinceEpoch}";
         await logBox.put(logId, HabitLog(
           id: logId,
           habitId: habit.id,
           date: today,
           isCompleted: true,
           userId: currentUserId,
         ));
      } else {
         // Remove log entry if unchecking today
         final logsToRemove = logBox.values.where((log) => 
            log.habitId == habit.id && 
            log.date.year == today.year && 
            log.date.month == today.month && 
            log.date.day == today.day &&
            (log.userId == currentUserId || log.userId == null)
         ).toList();
         
         for (var log in logsToRemove) {
           await log.delete();
         }
      }

      notifyListeners();
    }
  }
  
  // ...
  
  Future<List<double>> getWeeklyCompletionStats() async {
    final logBox = await Hive.openBox<HabitLog>('habit_logs');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final user = Supabase.instance.client.auth.currentUser;

    List<double> stats = [];
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final logsForDay = logBox.values.where((log) => 
        log.date.year == day.year && 
        log.date.month == day.month && 
        log.date.day == day.day &&
        log.isCompleted &&
        (log.userId == user?.id || log.userId == null)
      );
      stats.add(logsForDay.length.toDouble());
    }
    return stats;
  }

  Future<void> updateLogImage(String habitId, DateTime date, String? imagePath) async {
     final logBox = await Hive.openBox<HabitLog>('habit_logs');
     final user = Supabase.instance.client.auth.currentUser;
     
     // Find the log entry
     try {
       final logKey = logBox.keys.firstWhere((key) {
         final log = logBox.get(key);
         return log != null && 
                log.habitId == habitId && 
                log.date.year == date.year && 
                log.date.month == date.month && 
                log.date.day == date.day &&
                (log.userId == user?.id || log.userId == null);
       }, orElse: () => null);
       
       if (logKey != null) {
         final oldLog = logBox.get(logKey)!;
         final newLog = HabitLog(
           id: oldLog.id,
           habitId: oldLog.habitId,
           date: oldLog.date,
           isCompleted: oldLog.isCompleted,
           imagePath: imagePath,
           userId: oldLog.userId ?? user?.id, // Preserve or claim
         );
         await logBox.put(logKey, newLog);
         notifyListeners();
       } else {
         debugPrint("Log not found for image update");
       }
     } catch (e) {
       debugPrint("Error updating log image: $e");
     }
  }
  Future<Map<DateTime, int>> getHeatMapData() async {
    final logBox = await Hive.openBox<HabitLog>('habit_logs');
    final user = Supabase.instance.client.auth.currentUser;
    final Map<DateTime, int> heatMap = {};

    // Get logs for current user (or guest)
    final logs = logBox.values.where((log) => 
      log.isCompleted && (log.userId == user?.id || log.userId == null)
    );

    for (var log in logs) {
      // Normalize date to remove time components
      final date = DateTime(log.date.year, log.date.month, log.date.day);
      if (heatMap.containsKey(date)) {
        heatMap[date] = heatMap[date]! + 1;
      } else {
        heatMap[date] = 1;
      }
    }
    return heatMap;
  }
}
