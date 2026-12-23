import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/app_rules.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';
import 'package:todoquest/theme/app_durations.dart';
import 'package:todoquest/theme/background_palette.dart';
import 'package:todoquest/widgets/home_scene.dart';
import 'package:todoquest/widgets/island/island_stage.dart';

const _curves = {
  'beach': [3, 4, 5, 6, 7, 8],
  'green': [5, 6, 7, 8, 10, 12],
  'volcano': [7, 9, 11, 13, 15, 18],
  'snow': [10, 12, 15, 18, 21, 25],
};

Future<AppState> _state({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState();
  await state.init();
  return state;
}

void _add(AppState state, String title) {
  state.addTask(
    TaskDraft(title: title, checklist: const [], date: DateTime.now()),
  );
}

Future<void> _hit(AppState state, String title) async {
  _add(state, title);
  final task = state.tasks.singleWhere((task) => task.title == title);
  await state.toggleTaskCompleted(task.id);
  state.applyBattleImpact();
  await state.deleteTask(task.id);
}

Future<void> _finishPurify() => Future<void>.delayed(
  AppDurations.monsterPurify + const Duration(milliseconds: 50),
);

Future<void> _defeatEpisode(AppState state, String island, String tag) async {
  final hits = state.islandHp(island);
  for (var i = 0; i < hits; i++) {
    await _hit(state, '$tag-$island-$i');
  }
  expect(state.isIslandPurifying(island), isTrue);
  await _finishPurify();
}

Map<String, Object> _islandSave(Map<String, Map<String, int>> islands) => {
  StorageKeys.battleState: jsonEncode(islands),
};

Widget _app(AppState state, Widget child) {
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
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'four islands use the six-episode HP curve and heroAttackPower',
    () async {
      expect(AppRules.islandEpisodeHp, _curves);
      final state = await _state();
      expect(state.heroAttackPower, AppRules.battleDamagePerTask);
      for (final island in _curves.keys) {
        await state.setIslandId(island);
        for (var episode = 0; episode < 6; episode++) {
          expect(state.islandEpisode(island), episode);
          expect(state.islandMaxHp(island), _curves[island]![episode]);
          expect(state.islandHp(island), _curves[island]![episode]);
          final before = state.islandHp(island);
          await _hit(state, '$island-$episode-power');
          expect(state.islandHp(island), before - state.heroAttackPower);
          await _defeatEpisode(state, island, '$island-$episode');
          if (episode < 5) {
            expect(state.islandEpisode(island), episode + 1);
          }
        }
        expect(state.islandEpisode(island), 0);
        expect(state.islandBossClears(island), 1);
        expect(state.pendingStoryFromIslandId, island);
        expect(state.consumePendingStory(), island);
        expect(state.pendingStoryFromIslandId, isNull);
      }
      state.dispose();
    },
  );

  test(
    'task completion damages only the selected island and advances it',
    () async {
      for (final island in ['green', 'volcano', 'snow']) {
        final state = await _state();
        await state.setIslandId(island);
        final maxHp = state.islandMaxHp(island);
        await _hit(state, 'hit-$island');
        expect(state.islandHp(island), maxHp - 1);
        expect(state.islandHitSerial(island), 1);
        expect(state.islandHp('beach'), _curves['beach']![0]);
        expect(state.islandHitSerial('beach'), 0);

        await _defeatEpisode(state, island, 'clear-$island');
        expect(state.isIslandPurifying(island), isFalse);
        expect(state.islandPurifySerial(island), 1);
        expect(state.islandEpisode(island), 1);
        expect(state.islandHp(island), _curves[island]![1]);
        state.dispose();
      }
    },
  );

  test(
    'episode 6 boss clear records the story hook and returns to episode 1',
    () async {
      for (final island in _curves.keys) {
        final state = await _state(
          prefs: _islandSave({
            island: {'episode': 5, 'hp': 1, 'bossClears': 2},
          }),
        );
        await state.setIslandId(island);
        expect(state.islandEpisode(island), 5);
        await _hit(state, 'boss-$island');
        expect(state.islandBossClears(island), 3);
        expect(state.pendingStoryFromIslandId, isNull);
        await _finishPurify();
        expect(state.islandBossClears(island), 3);
        expect(state.pendingStoryFromIslandId, island);
        expect(state.islandEpisode(island), 0);
        expect(state.islandHp(island), _curves[island]![0]);
        expect(state.isBossNoticeVisibleOn(island), isTrue);
        expect(state.consumePendingStory(), island);
        expect(state.consumePendingStory(), isNull);
        state.dispose();
      }
    },
  );

  test(
    'battle_state_v1 restores each island and recovers the old format',
    () async {
      final saved = await _state(
        prefs: _islandSave({
          'beach': {'episode': 1, 'hp': 2, 'bossClears': 1},
          'green': {'episode': 2, 'hp': 3, 'bossClears': 0},
          'volcano': {'episode': 3, 'hp': 4, 'bossClears': 2},
          'snow': {'episode': 5, 'hp': 5, 'bossClears': 3},
        }),
      );
      expect(saved.islandEpisode('beach'), 1);
      expect(saved.islandHp('beach'), 2);
      expect(saved.islandBossClears('beach'), 1);
      expect(saved.islandEpisode('green'), 2);
      expect(saved.islandHp('green'), 3);
      expect(saved.islandEpisode('volcano'), 3);
      expect(saved.islandHp('volcano'), 4);
      expect(saved.islandBossClears('volcano'), 2);
      expect(saved.islandEpisode('snow'), 5);
      expect(saved.islandHp('snow'), 5);
      expect(saved.islandBossClears('snow'), 3);

      await saved.setIslandId('green');
      await _hit(saved, 'save-green');
      final prefs = await SharedPreferences.getInstance();
      final written = jsonDecode(
        prefs.getString(StorageKeys.battleState)!,
      ) as Map<String, dynamic>;
      expect(written['green']['episode'], 2);
      expect(written['green']['hp'], 2);
      expect(written['snow']['bossClears'], 3);
      saved.dispose();

      final restored = AppState();
      await restored.init();
      expect(restored.islandHp('green'), 2);
      expect(restored.islandEpisode('volcano'), 3);
      restored.dispose();

      final legacy = await _state(
        prefs: {
          StorageKeys.battleState: jsonEncode({
            'wave': 2,
            'hp': 3,
            'bossClears': 4,
          }),
        },
      );
      expect(legacy.islandEpisode('beach'), 5);
      expect(legacy.islandHp('beach'), 3);
      expect(legacy.islandBossClears('beach'), 4);
      expect(legacy.islandEpisode('green'), 0);
      legacy.dispose();

      final broken = await _state(
        prefs: {
          StorageKeys.battleState: jsonEncode({
            'wave': 9,
            'hp': 1,
            'bossClears': 0,
          }),
        },
      );
      expect(broken.islandEpisode('beach'), 0);
      expect(broken.islandHp('beach'), _curves['beach']![0]);
      broken.dispose();
    },
  );

  testWidgets('chapter pill shows the selected island episode', (tester) async {
    final state = await _state(
      prefs: _islandSave({
        'beach': {'episode': 2, 'hp': 5, 'bossClears': 0},
        'snow': {'episode': 5, 'hp': 25, 'bossClears': 0},
      }),
    );
    await tester.pumpWidget(
      _app(state, HomeScene(palette: BackgroundPalettes.resolve('default'))),
    );
    await tester.pump();
    expect(find.textContaining('3/6'), findsOneWidget);

    await state.setIslandId('snow');
    await tester.pump();
    expect(find.textContaining('6/6'), findsOneWidget);

    state.setIslandEpisode('snow', 0);
    await tester.pump();
    expect(find.textContaining('1/6'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('every island shows its HP bar and boss notice', (tester) async {
    for (final island in _curves.keys) {
      final state = await _state(
        prefs: _islandSave({
          island: {'episode': 5, 'hp': 1, 'bossClears': 0},
        }),
      );
      await state.setIslandId(island);
      await tester.pumpWidget(
        _app(state, Center(child: IslandStage(islandId: island))),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('monster-hp-bar')), findsOneWidget);
      expect(find.text('BOSS'), findsOneWidget);
      expect(find.byKey(ValueKey('monster:$island:5:0')), findsOneWidget);

      await _hit(state, 'ui-boss-$island');
      await tester.pump();
      expect(state.isIslandPurifying(island), isTrue);
      await tester.pump(
        AppDurations.monsterPurify + const Duration(milliseconds: 50),
      );
      expect(find.byKey(const ValueKey('boss-clear-notice')), findsOneWidget);
      expect(find.byKey(ValueKey('monster:$island:0:0')), findsOneWidget);
      await tester.pump(AppDurations.bossClearedNotice);
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
    }
  });
}
