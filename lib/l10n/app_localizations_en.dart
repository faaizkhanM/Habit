// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Habit';

  @override
  String greeting(String name) {
    return 'Hi $name';
  }

  @override
  String get roastIdiot => 'ⁱ';

  @override
  String get signUpTitle => 'Let’s pretend you have your life together.';

  @override
  String get loginTitle => 'Back again? Proud of you… kind of.';

  @override
  String get addHabitTitle => 'Add Habit';

  @override
  String get addHabitRoast => 'Be realistic this time.';

  @override
  String get habitDone => 'Done.';

  @override
  String get habitDoIt => 'Do it.';

  @override
  String get snackbarShocking => 'Shocking. You actually did it.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get roastMode => 'Roast Mode';

  @override
  String get hiddenRoast => 'Hidden Roast';

  @override
  String get language => 'Language';
}
