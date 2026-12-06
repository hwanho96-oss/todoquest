import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/theme/app_durations.dart';

import 'test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app boots with home tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    expect(find.byTooltip('Home'), findsWidgets);
  });

  testWidgets('deferred first frame is released by precache timeout', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();

    tester.binding.deferFirstFrame();
    await tester.pumpWidget(
      TodoquestApp(appState: appState, firstFrameDeferred: true),
    );
    await tester.pump(AppDurations.startupPrecacheTimeout);
    await pumpFrames(tester);

    expect(tester.binding.sendFramesToEngine, isTrue);
  });
}
