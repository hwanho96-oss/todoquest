import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/date_key.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/shop_item.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/theme/background_palette.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

Future<AppState> _init([DayClock? clock]) async {
  final state = AppState(dayClock: clock ?? const DayClock());
  await state.init();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('wrong stored types load defaults without throwing', () async {
    final clock = _FixedClock(DateTime(2026, 12, 16, 10));
    SharedPreferences.setMockInitialValues({
      'background_id': 1,
      'island_id': true,
      'island_name': 9,
      'gold': 'nope',
      'gold_goal': false,
      'first_launch_day': 3,
      StorageKeys.tasks: 7,
      StorageKeys.lastRolloverDay: false,
      StorageKeys.firstTaskCompleted: 'yes',
      StorageKeys.bundles: 2,
      StorageKeys.goalRecords: true,
      StorageKeys.shopOwned: 4,
      StorageKeys.shopEquipped: 5,
      StorageKeys.goldEarnedToday: 'x',
      StorageKeys.goldEarnedDay: 0,
    });

    final state = await _init(clock);
    expect(state.backgroundId, BackgroundPalettes.defaultId);
    expect(state.islandId, ArtAssets.defaultIslandId);
    expect(state.islandName, isNull);
    expect(state.gold, 0);
    expect(state.goldGoal, 200);
    expect(state.adventureDay, 1);
    expect(state.tasks, isEmpty);
    expect(state.bundles, isEmpty);
    expect(state.hasCompletedFirstTask, isFalse);
    expect(state.ownedIds, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    final storedDay = prefs.getString('first_launch_day');
    expect(storedDay, isNotNull);
    expect(DateTime.tryParse(storedDay!), isNotNull);
    expect(dateKey(DateTime.parse(storedDay)), dateKey(clock.today()));
  });

  test('negative stored gold loads as 0', () async {
    SharedPreferences.setMockInitialValues({'gold': -50});
    final state = await _init();
    expect(state.gold, 0);
  });

  test('awardGold stops at the daily goldGoal cap', () async {
    final state = await _init();
    await state.awardGold(150);
    expect(state.gold, 150);
    await state.awardGold(100);
    expect(state.gold, 200);
    await state.awardGold(40);
    expect(state.gold, 200);
  });

  test('concurrent buyItem spends the price only once', () async {
    final state = await _init();
    await state.awardGold(100);

    final first = state.buyItem('top_white_tee');
    final second = state.buyItem('top_white_tee');
    final results = await Future.wait([first, second]);

    expect(results.where((r) => r == ShopBuyResult.success), hasLength(1));
    expect(results.where((r) => r == ShopBuyResult.alreadyOwned), hasLength(1));
    expect(state.gold, 70);
    expect(state.isOwned('top_white_tee'), isTrue);
  });
}
