import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

class StorageService {
  static const String _habitsKey = 'habit_habits';
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  List<Habit> getHabits() {
    final String? habitsJson = _prefs.getString(_habitsKey);
    if (habitsJson == null) return [];

    final List<dynamic> decoded = jsonDecode(habitsJson);
    return decoded.map((e) => Habit.fromJson(e)).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final String encoded = jsonEncode(habits.map((e) => e.toJson()).toList());
    await _prefs.setString(_habitsKey, encoded);
  }

  Future<void> addHabit(Habit habit) async {
    final habits = getHabits();
    habits.add(habit);
    await saveHabits(habits);
  }

  Future<void> updateHabit(Habit updatedHabit) async {
    final habits = getHabits();
    final index = habits.indexWhere((h) => h.id == updatedHabit.id);
    if (index != -1) {
      habits[index] = updatedHabit;
      await saveHabits(habits);
    }
  }
}
