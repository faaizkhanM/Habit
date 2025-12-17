import 'package:hive/hive.dart';

part 'reward.g.dart';

@HiveType(typeId: 4)
class Reward extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double cost;

  @HiveField(3)
  final String icon;

  Reward({
    required this.id,
    required this.title,
    required this.cost,
    this.icon = '🎁',
  });
}
