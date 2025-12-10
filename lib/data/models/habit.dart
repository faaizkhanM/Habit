import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final DateTime? lastCompleted;

  @HiveField(4)
  final int streak;

  @HiveField(5)
  final String description;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final String icon;

  @HiveField(8)
  final String colorHex;

  @HiveField(9)
  final String frequency;

  @HiveField(10)
  final String? reminderTime;

  @HiveField(11)
  final bool autoCompleteBySensor;

  @HiveField(12)
  final int difficulty;

  @HiveField(13)
  final bool isActive;

  Habit({
    required this.id,
    required this.title,
    this.description = '',
    required this.createdAt,
    this.isCompleted = false,
    this.lastCompleted,
    this.streak = 0,
    this.icon = '📝',
    this.colorHex = 'FF4ECDC4',
    this.frequency = 'daily',
    this.reminderTime,
    this.autoCompleteBySensor = false,
    this.difficulty = 1,
    this.isActive = true,
  });

  // Placeholder for JSON serialization
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'createdAt': createdAt.toIso8601String(),
    'isCompleted': isCompleted,
    'lastCompleted': lastCompleted?.toIso8601String(),
    'streak': streak,
    'icon': icon,
    'colorHex': colorHex,
    'frequency': frequency,
    'reminderTime': reminderTime,
    'autoCompleteBySensor': autoCompleteBySensor,
    'difficulty': difficulty,
    'isActive': isActive,
  };

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      isCompleted: json['isCompleted'],
      lastCompleted: json['lastCompleted'] != null ? DateTime.parse(json['lastCompleted']) : null,
      streak: json['streak'],
      icon: json['icon'] ?? '📝',
      colorHex: json['colorHex'] ?? 'FF4ECDC4',
      frequency: json['frequency'] ?? 'daily',
      reminderTime: json['reminderTime'],
      autoCompleteBySensor: json['autoCompleteBySensor'] ?? false,
      difficulty: json['difficulty'] ?? 1,
      isActive: json['isActive'] ?? true,
    );
  }
}
