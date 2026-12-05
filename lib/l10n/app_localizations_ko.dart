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
  String completedSectionCount(int count) {
    return '완료 · $count';
  }

  @override
  String get createQuest => '퀘스트 만들기';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String chapterTitle(int number) {
    return '챕터$number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total 에피소드';
  }

  @override
  String get characterTagHwano => '화노 Lv.1000';

  @override
  String get characterTagSeonghi => '성희 Lv.100';

  @override
  String get characterTagBeobaek => '버백이 Lv.1';

  @override
  String get speechHwanoEncourage => '좋아, 하나 더!';

  @override
  String get speechSeonghiEncourage => '잘했어!';

  @override
  String get speechWelcomeSeonghi => '안녕!';

  @override
  String get speechWelcomeHwano => '어서 와!';

  @override
  String get speechBeobaekMeow => '냐!';

  @override
  String get memoryCardTitle => '기억 조각 1개를 찾았어요!';

  @override
  String get memoryCardSubtitle => '기억 도감에 추가됐어요 · 보러 가기 ›';

  @override
  String get islandSelectDone => '완료';

  @override
  String get allTasksDone => '모두 완료!';
}
