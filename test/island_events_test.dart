import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/island/island_events.dart';

void main() {
  const frame = Duration(milliseconds: 100);

  testWidgets('beach coconuts rest on 0, fall once, then return to 0', (
    tester,
  ) async {
    final seen = <String, Set<int>>{};
    late IslandEvents events;
    events = IslandEvents(
      islandId: 'beach',
      random: Random(1),
      onChanged: () {
        for (final path in [
          ArtAssets.beachCoconutL1Path,
          ArtAssets.beachCoconutL2Path,
          ArtAssets.beachCoconutR1Path,
          ArtAssets.beachCoconutR2Path,
        ]) {
          seen.putIfAbsent(path, () => {}).add(events.frameOf(path)!);
        }
      },
    );
    expect(events.frameOf(ArtAssets.beachCoconutL1Path), 0);
    expect(events.frameOf(ArtAssets.beachIslandPath), isNull);

    events.start();
    await tester.pump(const Duration(seconds: 181));
    await tester.pump(frame * 45);
    final maxFrames = seen.values.map((s) => s.reduce(max)).toList();
    expect(maxFrames.where((f) => f == 37), isNotEmpty);
    for (final path in seen.keys) {
      expect(events.frameOf(path), 0);
    }
    events.dispose();
  });

  testWidgets('snow penguin is hidden at rest and stop() resets', (
    tester,
  ) async {
    var played = false;
    late IslandEvents events;
    events = IslandEvents(
      islandId: 'snow',
      random: Random(2),
      onChanged: () => played |= events.penguinFrame != null,
    )..start();
    expect(events.penguinFrame, isNull);
    await tester.pump(const Duration(seconds: 181));
    await tester.pump(frame * 40);
    expect(played, isTrue);
    expect(events.penguinFrame, isNull);
    events.stop();
    expect(events.penguinFrame, isNull);
    events.dispose();
  });

  testWidgets('green woodpecker only shows sequence frames', (tester) async {
    final shown = <int>{};
    late IslandEvents events;
    events = IslandEvents(
      islandId: 'green',
      random: Random(3),
      onChanged: () =>
          shown.add(events.frameOf(ArtAssets.greenWoodpeckerPath)!),
    )..start();
    await tester.pump(const Duration(seconds: 30));
    events.stop();
    expect(shown, isNotEmpty);
    expect(shown.every((f) => f >= 0 && f <= 7), isTrue);
    expect(events.frameOf(ArtAssets.greenWoodpeckerPath), 0);
    events.dispose();
  });
}
