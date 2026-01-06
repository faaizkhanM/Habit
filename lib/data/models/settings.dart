import 'package:hive/hive.dart';

part 'settings.g.dart';

@HiveType(typeId: 3)
class Settings extends HiveObject {
  @HiveField(0)
  final String personalityMode; // 'roast' or 'wholesome'

  @HiveField(1, defaultValue: true)
  final bool showHiddenRoast;

  @HiveField(2)
  final String languageCode;

  @HiveField(3, defaultValue: true)
  final bool isDarkMode;

  @HiveField(4, defaultValue: true)
  final bool notificationsEnabled;

  @HiveField(5, defaultValue: false)
  final bool hasSeenOnboardingSummary;

  Settings({
    this.personalityMode = 'roast',
    this.showHiddenRoast = true,
    this.languageCode = 'en',
    this.isDarkMode = true,
    this.notificationsEnabled = true,
    this.hasSeenOnboardingSummary = false,
  });
}
