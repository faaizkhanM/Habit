import 'package:hive/hive.dart';

part 'habit_log.g.dart';

@HiveType(typeId: 2)
class HabitLog extends HiveObject {
  @HiveField(0)
  final String id; 

  @HiveField(1)
  final String habitId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final bool isCompleted;

  @HiveField(4)
  final String? imagePath;

  @HiveField(5)
  final String? userId;

  HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.isCompleted,
    this.imagePath,
    this.userId,
  });
}
