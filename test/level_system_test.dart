import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/app_rules.dart';
import 'package:todoquest/models/shop_item.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/shop_catalog.dart';
import 'package:todoquest/state/storage_keys.dart';

Future<AppState> _freshState() async {
  final state = AppState();
  await state.init();
  return state;
}

int _xpToReach(int level) {
  var total = 0;
  for (var current = 1; current < level; current++) {
    total += AppRules.xpRequiredForLevelUp(current);
  }
  return total;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('xpRequiredForLevelUp follows the balance formula', () {
    expect(AppRules.xpRequiredForLevelUp(1), 100);
    expect(AppRules.xpRequiredForLevelUp(2), 150);
    expect(
      AppRules.xpRequiredForLevelUp(5),
      ((AppRules.xpBaseForLevel2 + 4 * AppRules.xpStepPerLevel) *
              AppRules.xpDifficultyMultiplier)
          .round()
          .clamp(10, 999999),
    );
  });

  test('gainXp levels up, persists, and resetAllData clears XP', () async {
    final state = await _freshState();
    expect(state.userLevel, 1);
    expect(state.totalXp, 0);
    expect(state.xpForNextLevel, AppRules.xpRequiredForLevelUp(1));

    expect(await state.gainXp(40), isFalse);
    expect(state.xpIntoCurrentLevel, 40);
    expect(state.levelProgress, closeTo(0.4, 0.001));

    expect(await state.gainXp(60), isTrue);
    expect(state.userLevel, 2);
    expect(state.totalXp, 100);
    expect(state.xpIntoCurrentLevel, 0);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(StorageKeys.userXp), 100);

    final restored = await _freshState();
    expect(restored.totalXp, 100);
    expect(restored.userLevel, 2);

    await restored.resetAllData();
    expect(restored.totalXp, 0);
    expect(restored.userLevel, 1);
    expect(prefs.getInt(StorageKeys.userXp), isNull);
  });

  test('completing a task grants XP once', () async {
    final state = await _freshState();
    final id = state.tasks.first.id;
    await state.toggleTaskCompleted(id);
    expect(state.totalXp, AppRules.xpPerTaskCompletion);

    await state.toggleTaskCompleted(id);
    await state.toggleTaskCompleted(id);
    expect(state.totalXp, AppRules.xpPerTaskCompletion);
  });

  test('steel sword stays locked until level 5', () async {
    SharedPreferences.setMockInitialValues({'gold': 1000});
    final state = await _freshState();
    expect(state.userLevel, 1);
    expect(
      await state.buyItem('weapon_steel_sword'),
      ShopBuyResult.levelLocked,
    );
    expect(state.isOwned('weapon_steel_sword'), isFalse);

    await state.gainXp(_xpToReach(5));
    expect(state.userLevel, 5);
    final before = state.gold;
    expect(await state.buyItem('weapon_steel_sword'), ShopBuyResult.success);
    expect(state.isOwned('weapon_steel_sword'), isTrue);
    expect(state.gold, before - ShopCatalog.byId('weapon_steel_sword')!.price);

    await state.equipItem('weapon_steel_sword');
    expect(
      state.equippedId(ShopCatalog.byId('weapon_steel_sword')!.category),
      'weapon_steel_sword',
    );
  });

  test('sale weapon is charged at the 30 percent discount', () async {
    SharedPreferences.setMockInitialValues({'gold': 1000});
    final state = await _freshState();
    final item = ShopCatalog.byId('weapon_bow')!;
    final salePrice = (item.price * 0.7).round();
    final before = state.gold;

    expect(
      await state.buyItem(item.id, overridePrice: salePrice),
      ShopBuyResult.success,
    );
    expect(state.isOwned('weapon_bow'), isTrue);
    expect(state.gold, before - salePrice);
    expect(salePrice, lessThan(item.price));
  });

  test('level unlock weapons stay out of the general catalog list', () {
    expect(ShopCatalog.items, hasLength(10));
    expect(
      ShopCatalog.byCategory(
        ShopCatalog.items
            .firstWhere((item) => item.id == 'weapon_bow')
            .category,
      ),
      hasLength(4),
    );
    expect(ShopCatalog.levelUnlockWeapons, hasLength(3));
    expect(ShopCatalog.byId('weapon_hunter_bow'), isNotNull);
  });
}
