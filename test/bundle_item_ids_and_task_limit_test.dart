import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';

import 'test_helpers.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}

/// Sunday, 2026-12-06.
final _today = DateTime(2026, 12, 6, 10);

Map<String, dynamic> _itemJson(String id) => {
  'id': id,
  'name': 'Water',
  'period': 'week',
  'target': 700,
  'unit': 'ml',
  'step': 100,
};

Map<String, dynamic> _bundleJson(String id, String itemId) => {
  'id': id,
  'name': id,
  'kind': 'amount',
  'items': [_itemJson(itemId)],
  'createdAt': '2026-12-06T09:00:00.000',
};

Map<String, dynamic> _taskJson(
  String id,
  String date, {
  String repeat = 'none',
  bool completed = false,
  List<int> weekDays = const [],
}) => {
  'id': id,
  'title': id,
  'scheduledTime': '${date}T09:00:00.000',
  'hasTime': true,
  'date': date,
  'repeatKind': repeat,
  'weekDays': weekDays,
  'checklist': <String>[],
  'isCompleted': completed,
  'goldAwarded': false,
  'goldReward': 10,
};

Future<AppState> _loaded() async {
  final state = AppState(dayClock: _FixedClock(_today));
  await state.init();
  return state;
}

void _addTask(
  AppState state,
  String title,
  DateTime date, {
  TaskRepeatKind kind = TaskRepeatKind.none,
  List<int> weekDays = const [],
}) {
  state.addTask(
    TaskDraft(
      title: title,
      checklist: const [],
      date: date,
      repeatKind: kind,
      weekDays: weekDays,
    ),
  );
}

Future<void> _createBundle(WidgetTester tester, String name) async {
  await tester.tap(find.byTooltip('Create quest'));
  await pumpFrames(tester);
  await tester.tap(find.text('Create a goal bundle'));
  await pumpFrames(tester);
  Finder field(String hint) => find.widgetWithText(TextField, hint);
  await tester.enterText(field('e.g. Study'), name);
  await tester.enterText(field('e.g. Drink water'), 'Water');
  await tester.enterText(field('e.g. 700'), '700');
  await tester.enterText(field('e.g. 100'), '100');
  await tester.enterText(field('e.g. ml'), 'ml');
  await tester.pump();
  await tester.tap(find.text('Create'));
  await pumpFrames(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('two created bundles get different item ids and separate records', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState(dayClock: _FixedClock(_today));
    await state.init();
    await tester.pumpWidget(TodoquestApp(appState: state));
    await pumpFrames(tester);

    await _createBundle(tester, 'First');
    await _createBundle(tester, 'Second');

    expect(state.bundles, hasLength(2));
    final first = state.bundles[0].items.single;
    final second = state.bundles[1].items.single;
    expect(first.id, isNot(second.id));

    state.addGoalRecord(first, _today, first.step);
    expect(state.recordedOn(first.id, _today), first.step);
    expect(state.recordedOn(second.id, _today), 0);
  });

  test('deleting one bundle keeps records of another bundle', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.bundles: jsonEncode([
        _bundleJson('bundle_a', 'item_a'),
        _bundleJson('bundle_b', 'item_b'),
      ]),
      StorageKeys.goalRecords: jsonEncode({
        'item_a': {'2026-12-06': 100},
        'item_b': {'2026-12-06': 200},
      }),
    });
    final state = await _loaded();
    await state.deleteGoalBundle('bundle_a');
    expect(state.bundles.single.id, 'bundle_b');
    expect(state.recordedOn('item_b', _today), 200);
    expect(state.recordedOn('item_a', _today), 0);
  });

  test('deleting a bundle keeps a record id still used by another bundle', () async {
    final state = await _loaded();
    GoalItem item(String id) => GoalItem(
      id: id,
      name: 'Water',
      period: GoalPeriod.week,
      target: 700,
      unit: 'ml',
      step: 100,
    );
    state.addBundle(
      GoalBundle(
        id: 'b1',
        name: 'One',
        kind: GoalKind.amount,
        items: [item('shared')],
        createdAt: _today,
      ),
    );
    state.addBundle(
      GoalBundle(
        id: 'b2',
        name: 'Two',
        kind: GoalKind.amount,
        items: [item('shared')],
        createdAt: _today,
      ),
    );
    state.addGoalRecord(item('shared'), _today, 100);
    await state.deleteGoalBundle('b1');
    expect(state.recordedOn('shared', _today), 100);
  });

  test('stored bundles sharing an item id are split and records are copied', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.bundles: jsonEncode([
        _bundleJson('bundle_a', 'item_0'),
        _bundleJson('bundle_b', 'item_0'),
      ]),
      StorageKeys.goalRecords: jsonEncode({
        'item_0': {'2026-12-06': 300},
      }),
    });
    final state = await _loaded();
    expect(state.bundles[0].items.single.id, 'item_0');
    expect(state.bundles[1].items.single.id, 'bundle_b_item_0');
    expect(state.recordedOn('item_0', _today), 300);
    expect(state.recordedOn('bundle_b_item_0', _today), 300);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.bundles), contains('bundle_b_item_0'));
    expect(
      prefs.getString(StorageKeys.goalRecords),
      contains('bundle_b_item_0'),
    );

    state.addGoalRecord(state.bundles[1].items.single, _today, 100);
    expect(state.recordedOn('bundle_b_item_0', _today), 400);
    expect(state.recordedOn('item_0', _today), 300);

    await state.deleteGoalBundle('bundle_a');
    expect(state.recordedOn('bundle_b_item_0', _today), 400);

    final reloaded = await _loaded();
    expect(reloaded.bundles.single.items.single.id, 'bundle_b_item_0');
    expect(reloaded.recordedOn('bundle_b_item_0', _today), 400);
  });

  test('free limit counts future and other-weekday tasks outside today list', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.tasks: jsonEncode([
        for (var i = 0; i < 5; i++) _taskJson('future_$i', '2026-12-07'),
        for (var i = 0; i < 5; i++)
          _taskJson(
            'weekly_$i',
            '2026-12-01',
            repeat: 'weekly',
            weekDays: [2],
          ),
      ]),
    });
    final state = await _loaded();
    expect(state.tasks.length, lessThan(10));
    expect(state.hasReachedFreeTaskLimit, isTrue);

    _addTask(state, 'Tomorrow', DateTime(2026, 12, 7));
    _addTask(
      state,
      'Tuesday repeat',
      DateTime(2026, 12, 8),
      kind: TaskRepeatKind.weekly,
      weekDays: [2],
    );
    expect(state.activeTaskCount, 10);

    await state.setPremium(true);
    _addTask(state, 'Premium tomorrow', DateTime(2026, 12, 7));
    expect(state.activeTaskCount, 11);
  });

  test('past one-off tasks do not count toward the free limit', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.tasks: jsonEncode([
        for (var i = 0; i < 6; i++)
          _taskJson('past_done_$i', '2026-12-01', completed: true),
        for (var i = 0; i < 6; i++) _taskJson('past_open_$i', '2026-12-02'),
        for (var i = 0; i < 9; i++) _taskJson('today_$i', '2026-12-06'),
      ]),
    });
    final state = await _loaded();
    expect(state.activeTaskCount, 9);
    expect(state.hasReachedFreeTaskLimit, isFalse);
    _addTask(state, 'Allowed', DateTime(2026, 12, 7));
    expect(state.activeTaskCount, 10);
    _addTask(state, 'Blocked', DateTime(2026, 12, 7));
    expect(state.activeTaskCount, 10);
  });
}
