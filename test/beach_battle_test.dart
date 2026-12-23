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
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/island/island_stage.dart';

Future<AppState> _state(
  int tasks, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState();
  await state.init();
  for (var i = 0; i < tasks; i++) {
    state.addTask(
      TaskDraft(title: 'task $i', checklist: const [], date: DateTime.now()),
    );
  }
  return state;
}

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

Finder _monster(String island, int episode, int slot) =>
    find.byKey(ValueKey('monster:$island:$episode:$slot'));

String _sheetOf(WidgetTester tester, Finder monster) {
  final image = tester.widget<Image>(
    find.descendant(of: monster, matching: find.byType(Image)).first,
  );
  return (image.image as AssetImage).assetName;
}

Future<Map<String, dynamic>> _saved() async {
  final prefs = await SharedPreferences.getInstance();
  return jsonDecode(prefs.getString(StorageKeys.battleState)!)
      as Map<String, dynamic>;
}

Future<void> _complete(WidgetTester tester, AppState state, int index) async {
  await state.toggleTaskCompleted(state.tasks[index].id);
  await tester.pump();
}

/// Sword impact: F3 starts after 100 + 40 ms.
const _swordImpact = Duration(milliseconds: 140);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('each completion lowers HP by 1 at impact and saves it', (
    tester,
  ) async {
    final state = await _state(1);
    await tester.pumpWidget(_stage(state, 'beach'));
    expect(state.beachHp, AppRules.islandEpisodeHp['beach']![0]);

    await _complete(tester, state, 0);
    expect(state.beachHp, 3);
    await tester.pump(_swordImpact);
    expect(state.beachHp, 2);
    expect((await _saved())['beach']['hp'], 2);
    expect((await _saved())['beach']['episode'], 0);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('unchecking a completed task leaves HP unchanged', (
    tester,
  ) async {
    final state = await _state(1);
    await tester.pumpWidget(_stage(state, 'beach'));
    await _complete(tester, state, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(state.beachHp, 2);

    await state.toggleTaskCompleted(state.tasks[0].id);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(state.beachHp, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('completing again during an attack deals damage for each one', (
    tester,
  ) async {
    final state = await _state(2);
    await tester.pumpWidget(_stage(state, 'beach'));
    await _complete(tester, state, 0);
    await tester.pump(const Duration(milliseconds: 50));
    expect(state.beachHp, 3);

    await _complete(tester, state, 1);
    expect(state.beachHp, 2);
    await tester.pump(_swordImpact);
    expect(state.beachHp, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(state.beachHp, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  test(
    'HP 0 moves to the next wave and a purified boss returns to wave 0',
    () async {
      final state = await _state(
        0,
        prefs: {
          StorageKeys.battleState: jsonEncode({
            'wave': 0,
            'hp': 1,
            'bossClears': 0,
          }),
        },
      );
      state.addTask(
        TaskDraft(title: 'a', checklist: const [], date: DateTime.now()),
      );
      await state.toggleTaskCompleted(state.tasks.first.id);
      state.applyBattleImpact();
      expect(state.beachHp, 0);
      expect(state.isPurifying, isTrue);
      await Future<void>.delayed(
        AppDurations.monsterPurify + const Duration(milliseconds: 50),
      );
      expect(state.beachWave, 1);
      expect(state.beachHp, AppRules.islandEpisodeHp['beach']![1]);

      final boss = await _state(
        0,
        prefs: {
          StorageKeys.battleState: jsonEncode({
            'wave': 2,
            'hp': 1,
            'bossClears': 4,
          }),
        },
      );
      boss.addTask(
        TaskDraft(title: 'b', checklist: const [], date: DateTime.now()),
      );
      expect(boss.beachWave, 5);
      await boss.toggleTaskCompleted(boss.tasks.first.id);
      boss.applyBattleImpact();
      expect(boss.bossClearCount, 5);
      await Future<void>.delayed(
        AppDurations.monsterPurify + const Duration(milliseconds: 50),
      );
      expect(boss.beachWave, 0);
      expect(boss.beachHp, AppRules.islandEpisodeHp['beach']![0]);
      expect(boss.bossNoticeVisible, isTrue);
      state.dispose();
      boss.dispose();
    },
  );

  test('wave and HP survive a reload; broken data starts fresh', () async {
    final first = await _state(
      0,
      prefs: {
        StorageKeys.battleState: jsonEncode({
          'wave': 1,
          'hp': 2,
          'bossClears': 3,
        }),
      },
    );
    expect(first.beachWave, 1);
    expect(first.beachHp, 2);
    expect(first.bossClearCount, 3);
    first.dispose();

    final prefs = await SharedPreferences.getInstance();
    final again = AppState();
    await again.init();
    expect(prefs.getString(StorageKeys.battleState), isNotNull);
    expect(again.beachWave, 1);
    expect(again.beachHp, 2);
    again.dispose();

    final broken = await _state(0, prefs: {StorageKeys.battleState: '{oops'});
    expect(broken.beachWave, 0);
    expect(broken.beachHp, AppRules.islandEpisodeHp['beach']![0]);
    broken.dispose();

    final invalid = await _state(
      0,
      prefs: {
        StorageKeys.battleState: jsonEncode({
          'wave': 9,
          'hp': 1,
          'bossClears': 0,
        }),
      },
    );
    expect(invalid.beachWave, 0);
    expect(invalid.beachHp, AppRules.islandEpisodeHp['beach']![0]);
    invalid.dispose();
  });

  testWidgets('monsters show on all four islands', (tester) async {
    final state = await _state(0);
    const firstSheets = {
      'beach': 'assets/monsters/beach/island1_bat_idle_4f.png',
      'green': 'assets/monsters/green/island2_spirit_idle_4f.png',
      'volcano': 'assets/monsters/volcano/island3_tribal_idle_2f.png',
      'snow': 'assets/monsters/snow/island4_iceimp_idle_2f.png',
    };
    for (final entry in firstSheets.entries) {
      await tester.pumpWidget(_stage(state, entry.key));
      await tester.pump();
      for (var slot = 0; slot < 5; slot++) {
        expect(_monster(entry.key, 0, slot), findsOneWidget);
      }
      expect(_sheetOf(tester, _monster(entry.key, 0, 0)), entry.value);
    }
    await tester.pumpWidget(_stage(state, 'beach'));
    await tester.pump();
    expect(
      _sheetOf(tester, _monster('beach', 0, 4)),
      endsWith('i1_bat_idle_8f.png'),
    );
    expect(
      ArtAssets.beachSkeletonIdle,
      'assets/monsters/beach/island1_skeleton_idle_2f.png',
    );
    expect(find.text('박쥐'), findsOneWidget);

    for (final id in ['green', 'volcano', 'snow']) {
      await tester.pumpWidget(_stage(state, id));
      await tester.pump();
      expect(find.byKey(const ValueKey('monster-hp-bar')), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
