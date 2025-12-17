import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';
import '../services/roast_engine.dart';
import '../services/rpg_service.dart';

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
      await _ensureProfileExists();
      _habits = _habitService.getHabits();
      await _checkDailyReset();
    } catch (e) {
      debugPrint("Error loading habits: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _ensureProfileExists() async {
    final userBox = await Hive.openBox<UserProfile>('user_profile');
    if (userBox.isEmpty) {
      await userBox.add(UserProfile(
        name: 'Hero',
        age: 25,
        sleepHours: 8,
        weightKg: 70,
        heightCm: 175,
        allergies: [],
        weakPoints: [],
        languageCode: 'en',
        createdAt: DateTime.now(),
      ));
    }
  }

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

  Future<void> addHabit(String title, String description) async {
    final newHabit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    _habits.add(newHabit);
    await _habitService.addHabit(newHabit);
    await NotificationService().scheduleReminder(newHabit);
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await _habitService.updateHabit(habit);
      await NotificationService().scheduleReminder(habit);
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

      notifyListeners();
    }
  }

  String getDailyRoast() {
    int daysMissed = 0; // Usage of this param can be refined later based on RPG stats
    return RoastEngine.getRoast(daysMissed);
  }
}
