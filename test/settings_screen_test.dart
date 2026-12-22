import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/screens/settings/settings_screen.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';

import 'test_helpers.dart';

Future<AppState> _pumpSettings(WidgetTester tester) async {
  tester.platformDispatcher.localeTestValue = const Locale('ko');
  tester.platformDispatcher.localesTestValue = const [Locale('ko')];
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final state = await pumpShopApp(tester);
  final context = tester.element(find.byType(Scaffold).first);
  GoRouter.of(context).push('/settings');
  await pumpFrames(tester);
  expect(find.byType(SettingsScreen), findsOneWidget);
  return state;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await pumpFrames(tester, duration: const Duration(milliseconds: 500));
}

void main() {
  testWidgets('language selection switches the app language and is saved', (
    tester,
  ) async {
    final state = await _pumpSettings(tester);
    expect(find.text('언어'), findsOneWidget);
    expect(state.localeCode, isNull);

    await _tapText(tester, '언어');
    expect(find.text('시스템 기본'), findsWidgets);
    await _tapText(tester, 'English');

    expect(state.localeCode, 'en');
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.localeCode), 'en');

    final restored = AppState();
    await restored.init();
    expect(restored.localeCode, 'en');
  });

  testWidgets('reminder and sound effect toggles are saved', (tester) async {
    final state = await _pumpSettings(tester);
    expect(state.reminderEnabled, isFalse);
    expect(state.sfxEnabled, isTrue);
    expect(state.reminderHour, 9);
    expect(state.reminderMinute, 0);
    expect(find.text('리마인더 시간'), findsNothing);

    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(2));
    await tester.tap(switches.at(0));
    await pumpFrames(tester);
    expect(state.reminderEnabled, isTrue);
    expect(find.text('리마인더 시간'), findsOneWidget);

    await tester.tap(find.byType(Switch).at(1));
    await pumpFrames(tester);
    expect(state.sfxEnabled, isFalse);

    await state.setReminderTime(21, 30);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(StorageKeys.reminderEnabled), isTrue);
    expect(prefs.getBool(StorageKeys.sfxEnabled), isFalse);
    expect(prefs.getInt(StorageKeys.reminderHour), 21);
    expect(prefs.getInt(StorageKeys.reminderMinute), 30);

    final restored = AppState();
    await restored.init();
    expect(restored.reminderEnabled, isTrue);
    expect(restored.sfxEnabled, isFalse);
    expect(restored.reminderHour, 21);
    expect(restored.reminderMinute, 30);
  });

  testWidgets('data reset needs two confirmations and then clears data', (
    tester,
  ) async {
    final state = await _pumpSettings(tester);
    await state.setIslandName('테스트 섬');
    await state.setIslandId('snow');
    await pumpFrames(tester);

    await _tapText(tester, '모든 데이터 초기화');
    expect(find.text('모든 데이터를 초기화할까요?'), findsOneWidget);
    await _tapText(tester, '취소');
    expect(state.islandName, '테스트 섬');

    await _tapText(tester, '모든 데이터 초기화');
    await _tapText(tester, '계속');
    expect(
      find.text('모든 할일, 섬 진행도, 빛의 힘, 아이템이 초기화돼요'),
      findsOneWidget,
    );
    await _tapText(tester, '취소');
    expect(state.islandName, '테스트 섬');
    expect(state.islandId, 'snow');

    await _tapText(tester, '모든 데이터 초기화');
    await _tapText(tester, '계속');
    await _tapText(tester, '초기화');

    expect(state.islandName, isNull);
    expect(state.islandId, 'beach');
    expect(state.gold, 0);
    expect(find.text('모든 데이터를 초기화했어요'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('island_name'), isNull);
  });
}
