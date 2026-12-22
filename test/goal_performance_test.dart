import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/widgets/stats/goal_performance_results.dart';

class _FixedClock extends DayClock {
  const _FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}

GoalItem _item(
  GoalPeriod period, {
  String id = 'item_0',
  String name = 'Reading',
  int target = 30,
}) => GoalItem(
  id: id,
  name: name,
  period: period,
  target: target,
  unit: '',
  step: 5,
);

GoalBundle _bundle(String id, String name, List<GoalItem> items) => GoalBundle(
  id: id,
  name: name,
  kind: GoalKind.time,
  items: items,
  createdAt: DateTime(2026, 12, 6),
);

Future<void> _pumpResults(
  WidgetTester tester,
  AppState state,
  GoalPeriod period,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: GoalPerformanceResults(
              period: period,
              day: DateTime(2026, 12, 8),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  late AppState state;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    state = AppState(dayClock: _FixedClock(DateTime(2026, 12, 31, 10)));
  });

  test('totalForPeriod sums the Monday-to-Sunday week', () {
    final item = _item(GoalPeriod.month);
    state.addGoalRecord(item, DateTime(2026, 12, 6), 1); // Sunday
    state.addGoalRecord(item, DateTime(2026, 12, 7), 2); // Monday
    state.addGoalRecord(item, DateTime(2026, 12, 13), 4); // Sunday
    state.addGoalRecord(item, DateTime(2026, 12, 14), 8); // Monday

    expect(
      state.totalForPeriod(item.id, GoalPeriod.week, DateTime(2026, 12, 10)),
      6,
    );
    expect(
      state.totalForPeriod(item.id, GoalPeriod.week, DateTime(2026, 12, 6)),
      1,
    );
  });

  test('totalForPeriod sums only the month of the anchor day', () {
    final item = _item(GoalPeriod.week);
    state.addGoalRecord(item, DateTime(2026, 11, 30), 1);
    state.addGoalRecord(item, DateTime(2026, 12, 1), 2);
    state.addGoalRecord(item, DateTime(2026, 12, 31), 4);
    state.addGoalRecord(item, DateTime(2027, 1, 1), 8);

    expect(
      state.totalForPeriod(item.id, GoalPeriod.month, DateTime(2026, 12, 15)),
      6,
    );
    expect(
      state.totalForPeriod('missing', GoalPeriod.month, DateTime(2026, 12, 15)),
      0,
    );
  });

  testWidgets('weekly view shows only weekly items and hides other bundles', (
    tester,
  ) async {
    state.addBundle(
      _bundle('bundle_0', 'Study', [
        _item(GoalPeriod.week, id: 'w', name: 'Reading', target: 30),
        _item(GoalPeriod.month, id: 'm', name: 'Writing', target: 90),
      ]),
    );
    state.addBundle(
      _bundle('bundle_1', 'Health', [
        _item(GoalPeriod.month, id: 'h', name: 'Water', target: 700),
      ]),
    );

    await _pumpResults(tester, state, GoalPeriod.week);

    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('0 / 30 분'), findsOneWidget);
    expect(find.text('Writing'), findsNothing);
    expect(find.text('Health'), findsNothing);
    expect(find.text('Water'), findsNothing);
    expect(find.text('주간 목표 항목이 없어요.'), findsNothing);
  });

  testWidgets('monthly view shows only monthly items with original targets', (
    tester,
  ) async {
    state.addBundle(
      _bundle('bundle_0', 'Study', [
        _item(GoalPeriod.week, id: 'w', name: 'Reading', target: 30),
        _item(GoalPeriod.month, id: 'm', name: 'Writing', target: 90),
      ]),
    );
    state.addBundle(
      _bundle('bundle_1', 'Health', [
        _item(GoalPeriod.month, id: 'h', name: 'Water', target: 700),
      ]),
    );
    state.addBundle(
      _bundle('bundle_2', 'Weekly only', [
        _item(GoalPeriod.week, id: 'only', name: 'Walk', target: 10),
      ]),
    );

    await _pumpResults(tester, state, GoalPeriod.month);

    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Writing'), findsOneWidget);
    expect(find.text('0 / 90 분'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('0 / 700 분'), findsOneWidget);
    expect(find.text('Reading'), findsNothing);
    expect(find.text('Weekly only'), findsNothing);
    expect(find.text('Walk'), findsNothing);
    expect(find.text('0 / 150 분'), findsNothing);
  });

  testWidgets('weekly view shows an empty message when no weekly items exist', (
    tester,
  ) async {
    state.addBundle(
      _bundle('bundle_1', 'Health', [
        _item(GoalPeriod.month, id: 'h', name: 'Water', target: 700),
      ]),
    );

    await _pumpResults(tester, state, GoalPeriod.week);

    expect(find.text('주간 목표 항목이 없어요.'), findsOneWidget);
    expect(find.text('Health'), findsNothing);
    expect(find.text('Water'), findsNothing);
  });

  testWidgets(
    'monthly view shows an empty message when no monthly items exist',
    (tester) async {
      state.addBundle(
        _bundle('bundle_0', 'Study', [
          _item(GoalPeriod.week, id: 'w', name: 'Reading', target: 30),
        ]),
      );

      await _pumpResults(tester, state, GoalPeriod.month);

      expect(find.text('월간 목표 항목이 없어요.'), findsOneWidget);
      expect(find.text('Study'), findsNothing);
      expect(find.text('Reading'), findsNothing);
    },
  );
}
