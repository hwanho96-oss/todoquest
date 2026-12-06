import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/state/app_state.dart';

import 'test_helpers.dart';

Future<AppState> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final appState = AppState();
  await appState.init();
  await tester.pumpWidget(TodoquestApp(appState: appState));
  await pumpFrames(tester);
  return appState;
}

String _monthTitle(DateTime month) =>
    const DefaultMaterialLocalizations().formatMonthYear(month);

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Create quest'));
  await pumpFrames(tester);
  expect(find.text('Create a task'), findsOneWidget);
  expect(find.text('Create a goal bundle'), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plus menu opens bundle screen and close returns home', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openMenu(tester);

    await tester.tap(find.text('Create a goal bundle'));
    await pumpFrames(tester);
    expect(find.text('New goal bundle'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await pumpFrames(tester);
    expect(find.text('New goal bundle'), findsNothing);
    expect(find.byTooltip('Create quest'), findsOneWidget);
  });

  testWidgets('date row opens calendar overlay and saves picked day', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openMenu(tester);
    await tester.tap(find.text('Create a task'));
    await pumpFrames(tester);

    await tester.tap(find.byIcon(Icons.calendar_today));
    await pumpFrames(tester);
    expect(find.text('Pick a date'), findsOneWidget);
    expect(find.byType(CalendarDatePicker), findsNothing);

    // Tapping the dim backdrop closes without a change.
    await tester.tapAt(const Offset(4, 4));
    await pumpFrames(tester);
    expect(find.text('Pick a date'), findsNothing);

    await tester.tap(find.byIcon(Icons.calendar_today));
    await pumpFrames(tester);

    // Past months are out of range.
    await tester.tap(find.bySemanticsLabel('Previous month'));
    await pumpFrames(tester);
    final today = DateTime.now();
    final thisMonth = DateTime(today.year, today.month);
    expect(find.text(_monthTitle(thisMonth)), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Next month'));
    await pumpFrames(tester);
    final next = DateTime(today.year, today.month + 1);
    expect(find.text(_monthTitle(next)), findsOneWidget);

    await tester.tap(find.text('15'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await pumpFrames(tester);

    expect(find.text('Pick a date'), findsNothing);
    final m = next.month.toString().padLeft(2, '0');
    expect(find.text('${next.year}-$m-15'), findsOneWidget);
  });

  testWidgets('create task form inputs and submit', (tester) async {
    final appState = await _pumpApp(tester);
    await _openMenu(tester);

    await tester.tap(find.text('Create a task'));
    await pumpFrames(tester);
    expect(find.text('New task'), findsOneWidget);
    expect(find.text('Not set'), findsOneWidget);

    // Disabled while the title is empty.
    await tester.tap(find.text('Add'));
    await pumpFrames(tester);
    expect(find.text('New task'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), '  ');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.byTooltip('Remove item'), findsNothing);

    await tester.enterText(fields.at(1), 'Stretch');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Stretch'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove item'));
    await tester.pump();
    expect(find.text('Stretch'), findsNothing);

    expect(find.text('No repeat'), findsOneWidget);
    await tester.ensureVisible(find.text('No repeat'));
    await tester.tap(find.text('No repeat'));
    await pumpFrames(tester);
    for (final label in ['Daily', 'Weekly', 'Monthly', 'Yearly']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Monthly'));
    await pumpFrames(tester);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Monthly on day ${DateTime.now().day}'), findsOneWidget);

    await tester.ensureVisible(find.text('Choose a tag'));
    await tester.tap(find.text('Choose a tag'));
    await pumpFrames(tester);
    await tester.tap(find.text('Study'));
    await pumpFrames(tester);
    expect(find.text('Study'), findsOneWidget);

    await tester.enterText(fields.at(0), 'Morning run');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await pumpFrames(tester);
    expect(find.text('New task'), findsNothing);
    final added = appState.incompleteTasks.singleWhere(
      (t) => t.title == 'Morning run',
    );
    expect(added.repeatKind, TaskRepeatKind.monthly);
    expect(added.tagId, 'study');
    expect(added.hasTime, isFalse);
  });
}
