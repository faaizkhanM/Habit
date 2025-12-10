import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';
import '../services/roast_engine.dart';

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
    _habits = _habitService.getHabits();
    _isLoading = false;
    notifyListeners();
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
      final updatedHabit = Habit(
        id: habit.id,
        title: habit.title,
        description: habit.description,
        createdAt: habit.createdAt,
        isCompleted: !habit.isCompleted,
        lastCompleted: !habit.isCompleted ? DateTime.now() : habit.lastCompleted,
        streak: !habit.isCompleted ? habit.streak + 1 : habit.streak,
      );
      _habits[index] = updatedHabit;
      await _habitService.updateHabit(updatedHabit);
      notifyListeners();
    }
  }

  String getDailyRoast() {
    int daysMissed = 0;
    return RoastEngine.getRoast(daysMissed);
  }
}
