import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/models/hero_weapon_kind.dart';
import 'package:todoquest/models/shop_category.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/theme/app_durations.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/character/layered_character.dart';
import 'package:todoquest/widgets/island/home_hero.dart';

Future<AppState> _stateWithTasks(int count) async {
  final state = AppState();
  await state.init();
  for (var i = 0; i < count; i++) {
    state.addTask(
      TaskDraft(title: 'task $i', checklist: const [], date: DateTime.now()),
    );
  }
  return state;
}

Future<void> _pumpHero(WidgetTester tester, AppState state) async {
  const size = AppSpacing.heroFrameSize * AppSpacing.islandPixelScale * 1.0;
  await tester.pumpWidget(
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: const MaterialApp(
        home: Center(
          child: SizedBox(
            width: size,
            height: size,
            child: HomeHero(scale: AppSpacing.islandPixelScale),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Finder _attackFrame(String sheet, int frame) =>
    find.byKey(ValueKey('hero-attack-sheet:$sheet:$frame'));

Finder _vfx(String sheet) => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('attack-vfx:$sheet:');
});

Future<void> _complete(WidgetTester tester, AppState state, int index) async {
  await state.toggleTaskCompleted(state.tasks[index].id);
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('weapon ids map to attack kinds, missing id maps to sword', () {
    expect(heroWeaponKindForId('weapon_wood_sword'), HeroWeaponKind.sword);
    expect(heroWeaponKindForId('weapon_knight_sword'), HeroWeaponKind.sword);
    expect(heroWeaponKindForId('weapon_bow'), HeroWeaponKind.bow);
    expect(heroWeaponKindForId('weapon_staff'), HeroWeaponKind.staff);
    expect(heroWeaponKindForId(null), HeroWeaponKind.sword);
    expect(heroWeaponKindForId('unknown_weapon'), HeroWeaponKind.sword);
  });

  testWidgets('completing a task shows the attack sheet, then idle returns', (
    tester,
  ) async {
    final state = await _stateWithTasks(1);
    await _pumpHero(tester, state);
    expect(find.byType(LayeredCharacter), findsOneWidget);

    await _complete(tester, state, 0);
    expect(_attackFrame(ArtAssets.heroAttackSwordMale, 0), findsOneWidget);
    expect(find.byType(LayeredCharacter), findsNothing);

    await tester.pump(const Duration(milliseconds: 140));
    expect(_vfx(ArtAssets.vfxSwordSlashSheet), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(LayeredCharacter), findsOneWidget);
    expect(_attackFrame(ArtAssets.heroAttackSwordMale, 0), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('idle layers stay mounted through an attack', (tester) async {
    final state = await _stateWithTasks(1);
    await _pumpHero(tester, state);
    final idle = find.byType(LayeredCharacter, skipOffstage: false);
    final before = tester.state(idle);

    await _complete(tester, state, 0);
    expect(find.byType(LayeredCharacter), findsNothing);
    expect(tester.state(idle), same(before));

    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(LayeredCharacter), findsOneWidget);
    expect(tester.state(idle), same(before));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('unchecking a completed task does not attack', (tester) async {
    final state = await _stateWithTasks(1);
    await _pumpHero(tester, state);
    await _complete(tester, state, 0);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(LayeredCharacter), findsOneWidget);

    final tick = state.taskCompletedTick;
    await state.toggleTaskCompleted(state.tasks[0].id);
    await tester.pump();
    expect(state.taskCompletedTick, tick);
    expect(find.byType(LayeredCharacter), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'hero-attack-sheet:',
            ),
      ),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('completing again during an attack restarts from F1', (
    tester,
  ) async {
    final state = await _stateWithTasks(2);
    await _pumpHero(tester, state);
    await _complete(tester, state, 0);

    await tester.pump(const Duration(milliseconds: 300));
    expect(_attackFrame(ArtAssets.heroAttackSwordMale, 0), findsNothing);
    expect(_attackFrame(ArtAssets.heroAttackSwordMale, 3), findsOneWidget);

    await _complete(tester, state, 1);
    expect(_attackFrame(ArtAssets.heroAttackSwordMale, 0), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'hero-attack-sheet:${ArtAssets.heroAttackSwordMale}',
            ),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LayeredCharacter), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('equipped staff plays the staff attack and slam VFX', (
    tester,
  ) async {
    final state = await _stateWithTasks(1);
    await state.awardGold(100);
    await state.buyItem('weapon_staff');
    await state.equipItem('weapon_staff');
    expect(state.equippedId(ShopCategory.weapon), 'weapon_staff');
    await _pumpHero(tester, state);

    await _complete(tester, state, 0);
    expect(_attackFrame(ArtAssets.heroAttackStaffMale, 0), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 160));
    expect(_vfx(ArtAssets.vfxStaffSlamSheet), findsOneWidget);
    await tester.pump(AppDurations.monsterPurify);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('equipped bow plays the bow attack, arrow, and hit VFX', (
    tester,
  ) async {
    final state = await _stateWithTasks(1);
    await state.awardGold(100);
    await state.buyItem('weapon_bow');
    await state.equipItem('weapon_bow');
    await _pumpHero(tester, state);

    await _complete(tester, state, 0);
    expect(_attackFrame(ArtAssets.heroAttackBowMale, 0), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('hero-arrow')), findsOneWidget);
    expect(_vfx(ArtAssets.vfxBowHitSheet), findsNothing);

    await tester.pump(const Duration(milliseconds: 180));
    expect(find.byKey(const ValueKey('hero-arrow')), findsNothing);
    expect(_vfx(ArtAssets.vfxBowHitSheet), findsOneWidget);
    await tester.pump(AppDurations.monsterPurify);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
