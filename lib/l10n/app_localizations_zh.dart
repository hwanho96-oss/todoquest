// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => '首页';

  @override
  String get tabCharacter => '角色';

  @override
  String get tabStats => '统计';

  @override
  String get tabSettings => '设置';

  @override
  String adventureDay(int day) {
    return '冒险第$day天';
  }

  @override
  String get pageAll => '全部';

  @override
  String get pageTasks => '待办';

  @override
  String get pageAnalysis => '分析';

  @override
  String todayProgress(int completed, int total) {
    return '今日 $completed/$total 完成';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String get completedSection => '已完成';

  @override
  String get createQuest => '创建任务';

  @override
  String get defaultIslandName => 'Todoquest';
}
