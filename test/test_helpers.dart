import 'package:flutter_test/flutter_test.dart';

/// Home loops clouds / island bob forever, so `pumpAndSettle` never returns.
/// Advances frames for [duration] instead.
Future<void> pumpFrames(
  WidgetTester tester, {
  Duration duration = const Duration(seconds: 1),
}) async {
  const step = Duration(milliseconds: 50);
  var elapsed = Duration.zero;
  while (elapsed < duration) {
    await tester.pump(step);
    elapsed += step;
  }
}
