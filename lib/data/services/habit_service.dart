import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:projectapp/data/models/habit.dart';

class HabitService {
  final Box<Habit> _habitBox = Hive.box<Habit>('habits');

  List<Habit> getHabits() {
    return _habitBox.values.toList();
  }

  ValueListenable<Box<Habit>> getHabitsListenable() {
    return _habitBox.listenable();
  }

  Future<void> addHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit);
  }

  Future<void> updateHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit);
  }

  Future<void> deleteHabit(String id) async {
    await _habitBox.delete(id);
  }
}
