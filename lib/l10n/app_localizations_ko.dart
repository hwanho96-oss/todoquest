// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => '홈';

  @override
  String get tabCharacter => '캐릭터';

  @override
  String get tabStats => '통계';

  @override
  String get tabSettings => '설정';

  @override
  String adventureDay(int day) {
    return '모험 $day일째';
  }

  @override
  String get pageAll => '전체';

  @override
  String get pageTasks => '할 일';

  @override
  String get pageAnalysis => '분석';

  @override
  String todayProgress(int completed, int total) {
    return '오늘 $completed/$total 완료';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String get completedSection => '완료';

  @override
  String get createQuest => '퀘스트 만들기';

  @override
  String get defaultIslandName => 'Todoquest';
}
