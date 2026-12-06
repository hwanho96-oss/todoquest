import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/state/app_state.dart';

import 'test_helpers.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final appState = AppState();
  await appState.init();
  await tester.pumpWidget(TodoquestApp(appState: appState));
  await pumpFrames(tester);
}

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

  testWidgets('create task form inputs and submit', (tester) async {
    await _pumpApp(tester);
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
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Repeat daily'), findsOneWidget);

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
  });
}
