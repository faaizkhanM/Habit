import 'package:hive/hive.dart';

part 'habit_log.g.dart';

@HiveType(typeId: 2)
class HabitLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String habitId;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String feeling;

  @HiveField(4)
  final String notes;

  HabitLog({
    required this.id,
    required this.habitId,
    required this.timestamp,
    required this.feeling,
    this.notes = '',
  });
}
