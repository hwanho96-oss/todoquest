// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => 'Home';

  @override
  String get tabCharacter => 'Character';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabSettings => 'Settings';

  @override
  String adventureDay(int day) {
    return 'Adventure day $day';
  }

  @override
  String get pageAll => 'All';

  @override
  String get pageTasks => 'Tasks';

  @override
  String get pageAnalysis => 'Analysis';

  @override
  String todayProgress(int completed, int total) {
    return 'Today $completed/$total done';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String get completedSection => 'Completed';

  @override
  String get createQuest => 'Create quest';

  @override
  String get defaultIslandName => 'Todoquest';
}
