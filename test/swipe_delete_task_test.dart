import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';
import 'package:todoquest/theme/app_colors.dart';
import 'package:todoquest/theme/app_durations.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/swipe_delete_task.dart';
import 'package:todoquest/widgets/task_card.dart';

import 'test_helpers.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

final _tuesday = DateTime(2026, 12, 8, 10);

Future<AppState> _state([DateTime? now]) async {
  final state = AppState(dayClock: _FixedClock(now ?? _tuesday));
  await state.init();
  return state;
}

Future<AppState> _pumpApp(WidgetTester tester, {bool expanded = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final state = await _state();
  state.addTask(
    TaskDraft(
      title: 'Swipe target',
      date: DateTime(2026, 12, 8),
      repeatKind: TaskRepeatKind.none,
      checklist: const [],
    ),
  );
  await tester.pumpWidget(TodoquestApp(appState: state));
  await pumpFrames(tester);
  if (expanded) {
    state.requestTaskOverview();
    await pumpFrames(
      tester,
      duration:
          AppDurations.homeSheetExpandDuration +
          const Duration(milliseconds: 300),
    );
    expect(state.homeTasksExpanded, isTrue);
  }
  return state;
}

double _cardWidth(WidgetTester tester, {required bool completed}) {
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  return width *
      (completed
          ? AppSpacing.cardCompletedWidthFactor
          : AppSpacing.cardWidthFactor);
}

Finder _expandedCard(String title) {
  return find.descendant(
    of: find.byType(SwipeDeleteTask),
    matching: find.text(title),
  );
}

Future<void> _moveBySteps(
  TestGesture gesture,
  WidgetTester tester,
  Offset offset, {
  int steps = 10,
}) async {
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(offset / steps.toDouble());
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Color? _iconColor(WidgetTester tester, String title) {
  final icon = find.descendant(
    of: find.ancestor(
      of: find.text(title),
      matching: find.byType(SwipeDeleteTask),
    ),
    matching: find.byIcon(Icons.close),
  );
  return tester.widget<Icon>(icon).color;
}

Future<void> _finishAnimations(WidgetTester tester) async {
  await pumpFrames(
    tester,
    duration:
        AppDurations.swipeDeleteRemoveDuration +
        AppDurations.swipeDeleteSnapBackDuration +
        const Duration(milliseconds: 300),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('deleteTask removes the task and it stays gone after reload', () async {
    final state = await _state();
    state.addTask(
      TaskDraft(
        title: 'Daily repeat',
        date: DateTime(2026, 12, 8),
        repeatKind: TaskRepeatKind.daily,
        checklist: const [],
      ),
    );
    final task = state.tasks.singleWhere((t) => t.title == 'Daily repeat');

    await state.deleteTask(task.id);
    expect(state.tasks.any((t) => t.id == task.id), isFalse);

    await state.deleteTask('missing-id');

    final reloaded = await _state();
    expect(reloaded.tasks.any((t) => t.id == task.id), isFalse);

    final nextDay = await _state(DateTime(2026, 12, 9, 10));
    expect(nextDay.tasks.any((t) => t.title == 'Daily repeat'), isFalse);
  });

  test('deleting a rewarded task keeps gold and today earned amount', () async {
    final state = await _state();
    state.addTask(
      TaskDraft(
        title: 'Rewarded',
        date: DateTime(2026, 12, 8),
        repeatKind: TaskRepeatKind.none,
        checklist: const [],
      ),
    );
    final task = state.tasks.singleWhere((t) => t.title == 'Rewarded');
    await state.toggleTaskCompleted(task.id);

    final gold = state.gold;
    final prefs = await SharedPreferences.getInstance();
    final earned = prefs.getInt(StorageKeys.goldEarnedToday);
    expect(gold, greaterThan(0));

    await state.deleteTask(task.id);

    expect(state.gold, gold);
    expect(prefs.getInt(StorageKeys.goldEarnedToday), earned);
    final reloaded = await _state();
    expect(reloaded.gold, gold);
    expect(prefs.getInt(StorageKeys.goldEarnedToday), earned);
  });

  testWidgets('expanded sheet deletes after swiping past the threshold', (
    tester,
  ) async {
    final state = await _pumpApp(tester, expanded: true);
    expect(find.byType(SwipeDeleteTask), findsWidgets);
    final width = _cardWidth(tester, completed: false);
    final distance = width * (AppSpacing.swipeDeleteThresholdRatio + 0.1);

    await tester.drag(_expandedCard('Swipe target'), Offset(-distance, 0));
    await _finishAnimations(tester);

    expect(state.tasks.any((t) => t.title == 'Swipe target'), isFalse);
  });

  testWidgets('expanded sheet deletes a completed task by swipe', (
    tester,
  ) async {
    final state = await _pumpApp(tester, expanded: true);
    final task = state.tasks.singleWhere((t) => t.title == 'Swipe target');
    await state.toggleTaskCompleted(task.id);
    await tester.pump();

    final width = _cardWidth(tester, completed: true);
    final distance = width * (AppSpacing.swipeDeleteThresholdRatio + 0.1);
    await tester.drag(_expandedCard('Swipe target'), Offset(-distance, 0));
    await _finishAnimations(tester);

    expect(state.tasks.any((t) => t.id == task.id), isFalse);
  });

  testWidgets('short swipe and swipe returned below threshold do not delete', (
    tester,
  ) async {
    final state = await _pumpApp(tester, expanded: true);
    final width = _cardWidth(tester, completed: false);

    await tester.drag(
      _expandedCard('Swipe target'),
      Offset(-width * (AppSpacing.swipeDeleteThresholdRatio * 0.4), 0),
    );
    await _finishAnimations(tester);
    expect(state.tasks.any((t) => t.title == 'Swipe target'), isTrue);

    final gesture = await tester.startGesture(
      tester.getCenter(_expandedCard('Swipe target')),
    );
    final armedDistance = width * (AppSpacing.swipeDeleteThresholdRatio + 0.15);
    await _moveBySteps(gesture, tester, Offset(-armedDistance, 0));
    expect(_iconColor(tester, 'Swipe target'), AppColors.swipeDeleteArmed);
    await _moveBySteps(gesture, tester, Offset(armedDistance * 0.8, 0));
    expect(_iconColor(tester, 'Swipe target'), AppColors.swipeDeleteIdle);
    await gesture.up();
    await _finishAnimations(tester);

    expect(state.tasks.any((t) => t.title == 'Swipe target'), isTrue);
  });

  testWidgets('collapsed home list does not delete on a left swipe', (
    tester,
  ) async {
    final state = await _pumpApp(tester);
    expect(state.homeTasksExpanded, isFalse);
    expect(find.byType(SwipeDeleteTask), findsNothing);

    final width = _cardWidth(tester, completed: false);
    final card = find.descendant(
      of: find.byType(TaskCard),
      matching: find.text('Swipe target'),
    );
    expect(card, findsWidgets);
    await tester.drag(
      card.first,
      Offset(-width * AppSpacing.swipeDeleteMaxRatio, 0),
    );
    await _finishAnimations(tester);

    expect(state.tasks.any((t) => t.title == 'Swipe target'), isTrue);
  });

  testWidgets('delete X exposes the remove accessibility label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester, expanded: true);
    final width = _cardWidth(tester, completed: false);
    final gesture = await tester.startGesture(
      tester.getCenter(_expandedCard('Swipe target')),
    );
    await _moveBySteps(gesture, tester, Offset(-width * 0.3, 0));

    final label = AppLocalizations.of(
      tester.element(find.byType(SwipeDeleteTask).first),
    ).a11yRemoveItem;
    expect(find.bySemanticsLabel(label), findsWidgets);
    await gesture.up();
    await _finishAnimations(tester);
    semantics.dispose();
  });
}
