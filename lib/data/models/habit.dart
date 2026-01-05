import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2, defaultValue: false)
  bool isCompleted;

  @HiveField(3)
  DateTime? lastCompleted;

  @HiveField(4)
  int streak;

  @HiveField(5)
  String description;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  String icon;

  @HiveField(8)
  String colorHex;

  @HiveField(9)
  String frequency;

  @HiveField(10)
  String? reminderTime;

  @HiveField(11, defaultValue: false)
  bool autoCompleteBySensor;

  @HiveField(12)
  int difficulty;

  @HiveField(13, defaultValue: true)
  final bool isActive;

  @HiveField(14)
  final String? userId;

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
    this.userId,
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
