import 'package:hive/hive.dart';

part 'settings.g.dart';

@HiveType(typeId: 3)
class Settings extends HiveObject {
  @HiveField(0)
  final String personalityMode; // 'roast' or 'wholesome'

  @HiveField(1)
  final bool showHiddenRoast;

  @HiveField(2)
  final String languageCode;

  Settings({
    this.personalityMode = 'roast',
    this.showHiddenRoast = true,
    this.languageCode = 'en',
  });
}
