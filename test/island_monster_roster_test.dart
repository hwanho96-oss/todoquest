import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/island_episode_roster.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/island/battle/island_monster_layer.dart';
import 'package:todoquest/widgets/island/island_stage.dart';

const _ids = {
  'beach': [
    ['island1_bat', 'i1_bat'],
    ['island1_goblin', 'i1_goblin'],
    ['island1_skeleton', 'i1_skeleton'],
    ['island1_spider', 'i1_spider'],
    ['monkey_sidekick'],
    ['monkey'],
  ],
  'green': [
    ['island2_spirit', 'i2_spirit'],
    ['island2_sprout', 'i2_sprout'],
    ['island2_golem', 'i2_golem'],
    ['island2_flower', 'i2_flower'],
    ['toad'],
    ['croc'],
  ],
  'volcano': [
    ['island3_tribal', 'i3_ogre'],
    ['island3_ghost', 'i3_firecat'],
    ['island3_pumpkin', 'i3_pumpkin'],
    ['island3_purple', 'i3_crystal'],
    ['eyeball'],
    ['snake'],
  ],
  'snow': [
    ['island4_iceimp', 'i4_iceimp'],
    ['island4_crystal', 'i4_wisp'],
    ['island4_iceimp_big', 'i4_icebear'],
    ['island4_snowbeast', 'i4_snowbeast'],
    ['ice_knight'],
    ['iceking'],
  ],
};

const _sidekickFeet = {
  'beach': [Offset(112, 150), Offset(136, 155), Offset(158, 150)],
  'green': [Offset(112, 150), Offset(136, 155), Offset(158, 150)],
  'volcano': [Offset(128, 148), Offset(150, 153), Offset(170, 146)],
  'snow': [Offset(124, 148), Offset(146, 153), Offset(166, 147)],
};

Widget _stage(AppState state, String islandId) {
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
      home: Scaffold(
        body: Center(child: IslandStage(islandId: islandId)),
      ),
    ),
  );
}

List<String> _paintOrder(WidgetTester tester) {
  final stack = tester.widget<Stack>(
    find
        .descendant(
          of: find.byType(IslandMonsterLayer),
          matching: find.byType(Stack),
        )
        .first,
  );
  return [
    for (final child in stack.children)
      if (child.key is ValueKey<String>) (child.key! as ValueKey<String>).value,
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('island episode groups have the expected count, ids, and feet', () {
    const baseMinions = [
      Offset(110, 140),
      Offset(115, 154),
      Offset(138, 153),
      Offset(156, 142),
    ];
    for (final island in _ids.keys) {
      for (var episode = 0; episode < 6; episode++) {
        final group = IslandEpisodeRoster.group(island, episode);
        final ids = _ids[island]![episode];
        if (episode < 4) {
          expect(group, hasLength(5));
          expect(
            [for (final m in group) m.def.id],
            [ids[0], ids[0], ids[0], ids[0], ids[1]],
          );
          expect(group.last.foot, const Offset(129, 137));
          expect(group.last.representative, isTrue);
          for (var i = 0; i < 4; i++) {
            expect(group[i].foot.dy, baseMinions[i].dy);
            expect(
              (group[i].foot.dx - baseMinions[i].dx).abs(),
              lessThanOrEqualTo(5),
            );
          }
        } else if (episode == 4) {
          expect(group, hasLength(3));
          expect([for (final m in group) m.def.id], [ids[0], ids[0], ids[0]]);
          expect([for (final m in group) m.foot], _sidekickFeet[island]);
          expect(group[1].representative, isTrue);
          expect(group[0].representative, isFalse);
          expect(group[2].representative, isFalse);
        } else {
          expect(group, hasLength(1));
          expect(group.single.def.id, ids[0]);
          expect(group.single.foot, const Offset(134, 140));
          expect(group.single.representative, isTrue);
        }
      }
    }
    expect(IslandEpisodeRoster.group('snow', 5).single.def.feetRow, 82.5);
    expect(IslandEpisodeRoster.group('snow', 5).single.def.centerX, 47.8);
    expect(IslandEpisodeRoster.group('beach', 4)[1].def.shadowDx, -2);
  });

  test('hero feet use the left-side position of each island', () {
    expect(AppSpacing.islandHeroFeet, {
      'beach': const Offset(66, 142),
      'green': const Offset(68, 143),
      'volcano': const Offset(84, 140),
      'snow': const Offset(83, 136),
    });
  });

  testWidgets(
    'every island shows its episode and setIslandEpisode changes it',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.init();
      for (final island in _ids.keys) {
        expect(state.islandEpisode(island), 0);
        await tester.pumpWidget(_stage(state, island));
        await tester.pump();
        expect(find.byKey(ValueKey('monster:$island:0:0')), findsOneWidget);
        expect(find.byKey(ValueKey('monster:$island:0:4')), findsOneWidget);

        state.setIslandEpisode(island, 4);
        await tester.pump();
        expect(find.byKey(ValueKey('monster:$island:4:0')), findsOneWidget);
        expect(find.byKey(ValueKey('monster:$island:4:2')), findsOneWidget);
        expect(find.byKey(ValueKey('monster:$island:4:3')), findsNothing);
        expect(find.byKey(ValueKey('monster:$island:0:0')), findsNothing);

        state.setIslandEpisode(island, 5);
        await tester.pump();
        expect(find.byKey(ValueKey('monster:$island:5:0')), findsOneWidget);
        expect(find.byKey(ValueKey('monster:$island:5:1')), findsNothing);
        expect(find.byKey(ValueKey('monster:$island:4:0')), findsNothing);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
    },
  );

  testWidgets('hero is placed at the island foot and bodies sort by foot y', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();
    const scale = AppSpacing.islandPixelScale;
    for (final island in _ids.keys) {
      await tester.pumpWidget(_stage(state, island));
      await tester.pump();
      final foot = AppSpacing.islandHeroFeet[island]!;
      final hero = tester.widget<Positioned>(
        find.byKey(const ValueKey('island-hero')),
      );
      expect(hero.left, (foot.dx - AppSpacing.islandHeroFootInCanvasX) * scale);
      expect(hero.top, (foot.dy - AppSpacing.islandHeroFootInCanvasY) * scale);

      final order = _paintOrder(tester);
      final shadows = order.where((key) => key.startsWith('monster-shadow:'));
      final firstBody = order.indexWhere(
        (key) => key.startsWith('monster:') || key == 'island-hero',
      );
      for (final shadow in shadows) {
        expect(order.indexOf(shadow), lessThan(firstBody));
      }

      final group = IslandEpisodeRoster.group(
        island,
        state.islandEpisode(island),
        bossClears: state.islandBossClears(island),
      );
      final expected =
          <(double, int, String)>[
            for (var slot = 0; slot < group.length; slot++)
              (
                group[slot].foot.dy,
                slot,
                'monster:$island:${state.islandEpisode(island)}:$slot',
              ),
            (foot.dy, group.length, 'island-hero'),
          ]..sort((a, b) {
            final byFoot = a.$1.compareTo(b.$1);
            return byFoot != 0 ? byFoot : a.$2.compareTo(b.$2);
          });
      final drawn = order
          .where((key) => key.startsWith('monster:') || key == 'island-hero')
          .toList();
      expect(drawn, [for (final entry in expected) entry.$3]);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
