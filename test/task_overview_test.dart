import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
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

Future<void> _createTask(WidgetTester tester, String title) async {
  await tester.tap(find.byTooltip('Create quest'));
  await pumpFrames(tester);
  await tester.tap(find.text('Create a task'));
  await pumpFrames(tester);
  await tester.enterText(find.byType(TextField).first, title);
  await tester.pump();
  await tester.tap(find.text('Add'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('create from home does not open overview', (tester) async {
    final state = await _pumpApp(tester);
    expect(state.taskOverviewTick, 0);

    await _createTask(tester, 'Overview task');
    await pumpFrames(tester, duration: const Duration(milliseconds: 500));
    expect(state.taskOverviewTick, 0);
    expect(find.text('New task'), findsNothing);

    await pumpFrames(tester, duration: const Duration(milliseconds: 2200));
    expect(state.homeTasksExpanded, isFalse);

    await pumpFrames(tester, duration: const Duration(milliseconds: 4000));
    expect(state.homeTasksExpanded, isFalse);
    expect(state.taskOverviewTick, 0);
  });

  testWidgets('create from another tab goes home without opening overview', (
    tester,
  ) async {
    final state = await _pumpApp(tester);
    await tester.tap(find.byTooltip('Calendar'));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('Create quest'));
    await pumpFrames(tester);
    await tester.tap(find.text('Create a task'));
    await pumpFrames(tester);
    await tester.enterText(find.byType(TextField).first, 'From stats');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await pumpFrames(tester, duration: const Duration(seconds: 3));

    expect(find.text('New task'), findsNothing);
    expect(find.byTooltip('Create quest'), findsOneWidget);
    expect(state.taskOverviewTick, 0);
    expect(state.homeTasksExpanded, isFalse);

    await pumpFrames(tester, duration: const Duration(seconds: 5));
    expect(state.homeTasksExpanded, isFalse);
  });

  testWidgets('manual request opens overview and auto-closes after 3s', (
    tester,
  ) async {
    final state = await _pumpApp(tester);
    state.requestTaskOverview();
    await pumpFrames(tester, duration: const Duration(milliseconds: 2700));
    expect(state.taskOverviewTick, 1);
    expect(state.homeTasksExpanded, isTrue);

    await pumpFrames(tester, duration: const Duration(milliseconds: 2500));
    expect(state.homeTasksExpanded, isTrue);

    await pumpFrames(tester, duration: const Duration(milliseconds: 1500));
    expect(state.homeTasksExpanded, isFalse);
  });

  testWidgets('second request while open only restarts the timer', (
    tester,
  ) async {
    final state = await _pumpApp(tester);
    state.requestTaskOverview();
    await pumpFrames(tester, duration: const Duration(milliseconds: 2500));
    expect(state.homeTasksExpanded, isTrue);

    state.requestTaskOverview();
    await pumpFrames(tester, duration: const Duration(seconds: 2));
    // Timer restarted by the second request: still open 2s later.
    expect(state.homeTasksExpanded, isTrue);
    await pumpFrames(tester, duration: const Duration(seconds: 2));
    expect(state.homeTasksExpanded, isFalse);
  });
}
