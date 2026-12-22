import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/app_rules.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/models/shop_category.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/character/layered_character.dart';
import 'package:todoquest/widgets/island/home_hero.dart';
import 'package:todoquest/widgets/island/island_stage.dart';
import 'package:todoquest/widgets/shop/shop_character_slot.dart';
import 'package:todoquest/core/day_clock.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

Widget _host(AppState state, Widget child) {
  return ChangeNotifierProvider<AppState>.value(
    value: state,
    child: MaterialApp(
      locale: const Locale('ko'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

List<String> _layers(WidgetTester tester, Type type) {
  final layered = tester.widget<LayeredCharacter>(
    find.descendant(
      of: find.byType(type),
      matching: find.byType(LayeredCharacter),
    ),
  );
  return [for (final layer in layered.layers) layer.assetPath];
}

Finder _attackSheet() => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('hero-attack-sheet:');
});

Future<AppState> _state({DayClock? clock}) async {
  final state = AppState(dayClock: clock ?? const DayClock());
  await state.init();
  return state;
}

void _add(
  AppState state,
  String title, {
  TaskRepeatKind kind = TaskRepeatKind.none,
}) {
  state.addTask(
    TaskDraft(
      title: title,
      checklist: const [],
      date: state.dayClock.today(),
      repeatKind: kind,
    ),
  );
}

String _id(AppState state, String title) =>
    state.tasks.singleWhere((task) => task.title == title).id;

const _swordImpact = Duration(milliseconds: 140);

final _woodSwordLayers = [
  ArtAssets.heroShadowPath,
  ArtAssets.heroMaleIdlePath,
  ArtAssets.heroWeaponSwordPath,
  ArtAssets.heroFistSwordMalePath,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('unequipped home hero and shop preview hold the wooden sword', (
    tester,
  ) async {
    final state = await _state();
    expect(state.equippedId(ShopCategory.weapon), isNull);

    await tester.pumpWidget(
      _host(state, const HomeHero(scale: AppSpacing.islandPixelScale)),
    );
    await tester.pump();
    expect(_layers(tester, HomeHero), _woodSwordLayers);

    await tester.pumpWidget(_host(state, const ShopCharacterSlot()));
    await tester.pump();
    expect(_layers(tester, ShopCharacterSlot), _woodSwordLayers);
    expect(state.equippedId(ShopCategory.weapon), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.shopEquipped), isNull);
    state.dispose();
  });

  testWidgets('rechecking the same task does not attack or damage again', (
    tester,
  ) async {
    final state = await _state();
    _add(state, 'same');
    await tester.pumpWidget(_host(state, const IslandStage(islandId: 'beach')));
    final id = _id(state, 'same');

    await state.toggleTaskCompleted(id);
    await tester.pump();
    expect(_attackSheet(), findsOneWidget);
    await tester.pump(_swordImpact);
    final hp = state.beachHp;
    expect(hp, AppRules.islandEpisodeHp['beach']![0] - 1);
    await tester.pump(const Duration(seconds: 1));

    final celebration = state.taskCompletedTick;
    await state.toggleTaskCompleted(id);
    await state.toggleTaskCompleted(id);
    await tester.pump();
    expect(state.taskCompletedTick, celebration + 1);
    expect(_attackSheet(), findsNothing);
    expect(find.byType(LayeredCharacter), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    expect(state.beachHp, hp);
    expect(state.pendingBattleDamage, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('rechecking after restart does not attack or damage again', (
    tester,
  ) async {
    final first = await _state();
    _add(first, 'saved');
    final id = _id(first, 'saved');
    await first.toggleTaskCompleted(id);
    first.applyBattleImpact();
    await first.toggleTaskCompleted(id);
    final hp = first.beachHp;
    first.dispose();

    final restored = await _state();
    final task = restored.tasks.singleWhere((task) => task.title == 'saved');
    expect(task.goldAwarded, isTrue);
    expect(task.isCompleted, isFalse);
    await tester.pumpWidget(
      _host(restored, const IslandStage(islandId: 'beach')),
    );

    await restored.toggleTaskCompleted(task.id);
    await tester.pump();
    expect(_attackSheet(), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(restored.beachHp, hp);
    expect(restored.pendingBattleDamage, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    restored.dispose();
  });

  testWidgets('first completion of another task attacks and lowers HP by 1', (
    tester,
  ) async {
    final state = await _state();
    _add(state, 'first');
    _add(state, 'other');
    await tester.pumpWidget(_host(state, const IslandStage(islandId: 'beach')));

    await state.toggleTaskCompleted(_id(state, 'first'));
    await tester.pump(_swordImpact);
    await tester.pump(const Duration(seconds: 1));
    final hp = state.beachHp;
    expect(hp, AppRules.islandEpisodeHp['beach']![0] - 1);

    await state.toggleTaskCompleted(_id(state, 'other'));
    await tester.pump();
    expect(_attackSheet(), findsOneWidget);
    await tester.pump(_swordImpact);
    expect(state.beachHp, hp - 1);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('first completion still attacks after the daily light cap', (
    tester,
  ) async {
    final state = await _state();
    await state.awardGold(AppRules.dailyGoldCap);
    expect(state.lightPowerEarnedToday, AppRules.dailyGoldCap);
    _add(state, 'capped');
    await tester.pumpWidget(_host(state, const IslandStage(islandId: 'beach')));
    final gold = state.gold;
    final hp = state.beachHp;

    await state.toggleTaskCompleted(_id(state, 'capped'));
    await tester.pump();
    expect(state.gold, gold);
    expect(_attackSheet(), findsOneWidget);
    expect(state.battleAttackTick, 1);
    await tester.pump(_swordImpact);
    expect(state.beachHp, hp - 1);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  test(
    'repeating task attacks on its first completion of the next day',
    () async {
      final clock = _FixedClock(DateTime(2026, 12, 6, 10));
      final state = await _state(clock: clock);
      _add(state, 'daily', kind: TaskRepeatKind.daily);
      final id = _id(state, 'daily');
      await state.toggleTaskCompleted(id);
      await state.toggleTaskCompleted(id);
      await state.toggleTaskCompleted(id);
      expect(state.battleAttackTick, 1);

      clock.fixed = DateTime(2026, 12, 7, 10);
      final next = state.tasks.singleWhere((task) => task.title == 'daily');
      expect(next.goldAwarded, isFalse);
      await state.toggleTaskCompleted(next.id);
      expect(state.battleAttackTick, 2);
      state.dispose();
    },
  );
}
