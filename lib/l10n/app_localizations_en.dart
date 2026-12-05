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
  String completedSectionCount(int count) {
    return 'Completed · $count';
  }

  @override
  String get createQuest => 'Create quest';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String chapterTitle(int number) {
    return 'Chapter $number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total episodes';
  }

  @override
  String get characterTagHwano => 'Hwano Lv.1000';

  @override
  String get characterTagSeonghi => 'Seonghi Lv.100';

  @override
  String get characterTagBeobaek => 'Beobaek Lv.1';

  @override
  String get speechHwanoEncourage => 'Nice, one more!';

  @override
  String get speechSeonghiEncourage => 'Nice work!';

  @override
  String get speechWelcomeSeonghi => 'Hi!';

  @override
  String get speechWelcomeHwano => 'Welcome!';

  @override
  String get speechBeobaekMeow => 'Nya!';

  @override
  String get memoryCardTitle => 'You found 1 memory shard!';

  @override
  String get memoryCardSubtitle => 'Added to the memory codex · View ›';

  @override
  String get islandSelectDone => 'Done';

  @override
  String get allTasksDone => 'All done!';
}
