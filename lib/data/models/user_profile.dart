import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int age;

  @HiveField(2)
  double sleepHours;

  @HiveField(3)
  double weightKg;

  @HiveField(4)
  double heightCm;

  @HiveField(5)
  List<String> allergies;

  @HiveField(6)
  List<String> weakPoints;

  @HiveField(7)
  String languageCode;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9, defaultValue: 50.0)
  double hp;

  @HiveField(10, defaultValue: 50.0)
  double maxHp;

  @HiveField(11, defaultValue: 0.0)
  double xp;

  @HiveField(12, defaultValue: 1)
  int level;

  @HiveField(13, defaultValue: 0.0)
  double gold;

  @HiveField(14)
  final String classType;

  @HiveField(15)
  final String userId;

  @HiveField(16)
  String? profilePicturePath;

  UserProfile({
    required this.userId,
    required this.name,
    required this.age,
    required this.sleepHours,
    required this.weightKg,
    required this.heightCm,
    required this.allergies,
    required this.weakPoints,
    required this.languageCode,
    required this.createdAt,
    this.hp = 50.0,
    this.maxHp = 50.0,
    this.xp = 0.0,
    this.level = 1,
    this.gold = 0.0,
    this.classType = 'Warrior',
    this.profilePicturePath,
  });
}
