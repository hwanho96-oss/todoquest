import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/character/character_layers.dart';
import 'package:todoquest/widgets/character/layered_character.dart';

void main() {
  test('hero sheets decode at their source size', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final body = await _decode(ArtAssets.heroMaleIdlePath);
    expect(body.width, 640);
    expect(body.height, AppSpacing.heroFrameSize);
    body.dispose();

    final shadow = await _decode(ArtAssets.heroShadowPath);
    expect(shadow.width, AppSpacing.heroFrameSize);
    expect(shadow.height, 7);
    shadow.dispose();

    final sword = await _decode(ArtAssets.heroWeaponSwordPath);
    expect(sword.width, AppSpacing.heroFrameSize);
    expect(sword.height, AppSpacing.heroFrameSize);
    sword.dispose();
  });
  testWidgets('static and missing layers settle at 2x', (tester) async {
    final display = (AppSpacing.heroFrameSize * AppSpacing.heroPreviewScale)
        .toDouble();
    await tester.pumpWidget(
      const MaterialApp(
        home: LayeredCharacter(
          layers: [
            CharacterLayer(
              assetPath: ArtAssets.heroShadowPath,
              sourceTop: AppSpacing.heroShadowSourceTop,
            ),
            CharacterLayer(assetPath: 'assets/characters/hero/missing.png'),
            CharacterLayer(assetPath: ArtAssets.heroWeaponSwordPath),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(display, 128);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox &&
            widget.width == display &&
            widget.height == display,
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is OverflowBox && widget.alignment == Alignment.bottomCenter,
      ),
      findsOneWidget,
    );
  });

  testWidgets('idle body blinks without throwing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LayeredCharacter(
          layers: [CharacterLayer(assetPath: ArtAssets.heroMaleIdlePath)],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Future<ui.Image> _decode(String path) async {
  final data = await rootBundle.load(path);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}
