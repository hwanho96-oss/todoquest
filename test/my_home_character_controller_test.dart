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

  testWidgets('tapping the character shows random lines without repeats', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    await tester.pump(const Duration(seconds: 5));
    expect(controller.isAutoMode, isTrue);

    String? previous;
    for (var i = 0; i < 20; i++) {
      controller.tapCharacter();
      final line = controller.interactionBubble;
      expect(controller.isAutoMode, isFalse);
      expect(MyHomeCharacterCarry.tapLineKeys, contains(line));
      if (previous != null) expect(line, isNot(previous));
      previous = line;
    }

    await tester.pump(const Duration(milliseconds: 2400));
    expect(controller.interactionBubble, previous);
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.interactionBubble, isNull);

    await tester.pump(const Duration(milliseconds: 2300));
    expect(controller.isAutoMode, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.isAutoMode, isTrue);
    controller.dispose();
  });

  testWidgets('carry moves clamped coordinates and restarts idle timer', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    controller.moveToUserTarget(0.8, 0.8);
    controller.startCarry();
    expect(controller.isCarried, isTrue);
    expect(controller.isMoving, isFalse);
    expect(controller.isAutoMode, isFalse);
    expect(controller.interactionBubble, MyHomeCharacterCarry.carryLineKey);

    controller.tapCharacter();
    expect(controller.interactionBubble, MyHomeCharacterCarry.carryLineKey);

    controller.updateCarry(2, -1);
    expect(controller.u, MyHomeFurniture.maxCoord);
    expect(controller.v, MyHomeFurniture.minCoord);

    controller.updateCarry(0.3, 0.4);
    expect(controller.u, closeTo(0.3, 0.0001));
    expect(controller.v, closeTo(0.4, 0.0001));
    expect(controller.facingLeft, isTrue);

    await tester.pump(const Duration(seconds: 6));
    expect(controller.isCarried, isTrue);
    expect(controller.isAutoMode, isFalse);

    controller.endCarry();
    expect(controller.isCarried, isFalse);
    expect(controller.interactionBubble, isNull);
    expect(controller.u, closeTo(0.3, 0.0001));
    expect(controller.v, closeTo(0.4, 0.0001));

    await tester.pump(const Duration(milliseconds: 4900));
    expect(controller.isAutoMode, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.isAutoMode, isTrue);
    controller.dispose();
  });

  testWidgets('opening the drawer stops movement and blocks auto mode', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    controller.moveToUserTarget(0.8, 0.8);
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.isMoving, isTrue);

    controller.setDrawerOpen(true);
    final stoppedU = controller.u;
    final stoppedV = controller.v;
    expect(controller.isMoving, isFalse);
    expect(controller.isAutoMode, isFalse);

    await tester.pump(const Duration(seconds: 20));
    expect(controller.isAutoMode, isFalse);
    expect(controller.isMoving, isFalse);
    expect(controller.u, stoppedU);
    expect(controller.v, stoppedV);

    controller.setDrawerOpen(false);
    await tester.pump(const Duration(milliseconds: 4900));
    expect(controller.isAutoMode, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.isAutoMode, isTrue);
    controller.dispose();
  });

  testWidgets('opening the drawer leaves auto mode and stays idle', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    await tester.pump(const Duration(seconds: 5));
    expect(controller.isAutoMode, isTrue);

    controller.setDrawerOpen(true);
    expect(controller.isAutoMode, isFalse);
    final stoppedU = controller.u;
    final stoppedV = controller.v;

    await tester.pump(const Duration(seconds: 20));
    expect(controller.isAutoMode, isFalse);
    expect(controller.u, stoppedU);
    expect(controller.v, stoppedV);
    controller.dispose();
  });

  testWidgets('enterAutoMode switches to auto mode immediately', (
    tester,
  ) async {
    final controller = MyHomeCharacterController();
    expect(controller.isAutoMode, isFalse);

    controller.enterAutoMode();
    expect(controller.isAutoMode, isTrue);

    controller.setDrawerOpen(true);
    expect(controller.isAutoMode, isFalse);
    controller.enterAutoMode();
    expect(controller.isAutoMode, isFalse);
    controller.setDrawerOpen(false);

    controller.startCarry();
    controller.enterAutoMode();
    expect(controller.isAutoMode, isFalse);
    controller.endCarry();

    controller.enterAutoMode();
    expect(controller.isAutoMode, isTrue);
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
