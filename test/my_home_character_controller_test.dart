import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/my_home/my_home_character_controller.dart';

class _InteractionRandom implements math.Random {
  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0.5;

  @override
  int nextInt(int max) => 0;
}

void main() {
  testWidgets('user tap movement updates the character coordinates', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    expect(controller.u, AppSpacing.myHomeCharacterU);
    expect(controller.v, AppSpacing.myHomeCharacterV);

    controller.moveToUserTarget(0.2, 0.7);
    expect(controller.isMoving, isTrue);
    expect(controller.facingLeft, isTrue);
    expect(controller.targetU, 0.2);
    expect(controller.targetV, 0.7);

    await tester.pump(const Duration(seconds: 2));
    expect(controller.isMoving, isFalse);
    expect(controller.u, closeTo(0.2, 0.0001));
    expect(controller.v, closeTo(0.7, 0.0001));
    controller.dispose();
  });

  testWidgets('no input for 5 seconds switches to auto mode', (tester) async {
    final controller = MyHomeCharacterController();
    await tester.pump(const Duration(milliseconds: 4900));
    expect(controller.isAutoMode, isFalse);

    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.isAutoMode, isTrue);

    controller.moveToUserTarget(0.6, 0.4);
    expect(controller.isAutoMode, isFalse);
    controller.dispose();
  });

  testWidgets('auto mode shows a furniture interaction bubble after arrival', (
    tester,
  ) async {
    const sofa = MyHomeFurniture(
      id: MyHomeFurniture.sofaId,
      name: '소파',
      placed: true,
      u: 0.30,
      v: 0.62,
    );
    final controller = MyHomeCharacterController(
      placedFurniture: () => const [sofa],
      random: _InteractionRandom(),
    );

    await tester.pump(const Duration(seconds: 5));
    expect(controller.isAutoMode, isTrue);

    String? seen;
    for (var i = 0; i < 80 && seen == null; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      seen = controller.interactionBubble;
    }

    expect(seen, '푹신하다~ 💤');
    expect(controller.u, closeTo(sofa.u, 0.0001));
    expect(
      controller.v,
      closeTo(sofa.v + AppSpacing.myHomeFurnitureFrontOffset, 0.0001),
    );
    controller.dispose();
  });

  testWidgets('dispose cancels timers without later notifications', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    controller.moveToUserTarget(0.8, 0.8);
    controller.dispose();

    await tester.pump(const Duration(seconds: 20));
    expect(controller.isAutoMode, isFalse);
  });
}
