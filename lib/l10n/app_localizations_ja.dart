// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabCharacter => 'キャラクター';

  @override
  String get tabStats => '統計';

  @override
  String get tabSettings => '設定';

  @override
  String adventureDay(int day) {
    return '冒険$day日目';
  }

  @override
  String get pageAll => 'すべて';

  @override
  String get pageTasks => 'タスク';

  @override
  String get pageAnalysis => '分析';

  @override
  String todayProgress(int completed, int total) {
    return '今日 $completed/$total 完了';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String get completedSection => '完了';

  @override
  String get createQuest => 'クエスト作成';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String chapterTitle(int number) {
    return 'チャプター$number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total エピソード';
  }

  @override
  String get characterTagHwano => 'ファノ Lv.1000';

  @override
  String get characterTagSeonghi => 'ソンヒ Lv.100';

  @override
  String get characterTagBeobaek => 'ボベキ Lv.1';

  @override
  String get speechHwanoEncourage => 'よし、もう一つ！';

  @override
  String get speechBeobaekMeow => 'にゃ！';
}
