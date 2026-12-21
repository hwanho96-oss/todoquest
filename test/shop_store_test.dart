import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/models/shop_category.dart';
import 'package:todoquest/models/shop_item.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/shop_catalog.dart';
import 'package:todoquest/state/storage_keys.dart';

Future<AppState> _freshState() async {
  final state = AppState();
  await state.init();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts with no owned or equipped items', () async {
    final state = await _freshState();
    expect(state.ownedIds, isEmpty);
    expect(state.equippedId(ShopCategory.top), isNull);
    expect(state.isOwned('top_white_tee'), isFalse);
  });

  test('buyItem returns notEnoughLight when gold is short', () async {
    final state = await _freshState();
    expect(state.gold, 0);

    final result = await state.buyItem('top_white_tee');
    expect(result, ShopBuyResult.notEnoughLight);
    expect(state.gold, 0);
    expect(state.isOwned('top_white_tee'), isFalse);
  });

  test(
    'buyItem spends gold and marks owned; second buy is alreadyOwned',
    () async {
      final state = await _freshState();
      await state.awardGold(100);

      final first = await state.buyItem('top_white_tee');
      expect(first, ShopBuyResult.success);
      expect(state.gold, 70);
      expect(state.isOwned('top_white_tee'), isTrue);
      expect(state.equippedId(ShopCategory.top), isNull);

      final second = await state.buyItem('top_white_tee');
      expect(second, ShopBuyResult.alreadyOwned);
      expect(state.gold, 70);
    },
  );

  test('cannot equip unowned; only one equipped per category', () async {
    final state = await _freshState();
    await state.awardGold(200);

    await state.equipItem('top_hoodie');
    expect(state.equippedId(ShopCategory.top), isNull);

    await state.buyItem('top_white_tee');
    await state.buyItem('top_hoodie');
    await state.equipItem('top_white_tee');
    expect(state.equippedId(ShopCategory.top), 'top_white_tee');

    await state.equipItem('top_hoodie');
    expect(state.equippedId(ShopCategory.top), 'top_hoodie');

    await state.equipItem('top_hoodie');
    expect(state.equippedId(ShopCategory.top), 'top_hoodie');

    await state.unequip(ShopCategory.top);
    expect(state.equippedId(ShopCategory.top), isNull);
  });

  test('owned and equipped survive reload', () async {
    final first = await _freshState();
    await first.awardGold(300);
    await first.buyItem('weapon_bow');
    await first.buyItem('top_hoodie');
    await first.equipItem('weapon_bow');
    await first.equipItem('top_hoodie');
    expect(first.gold, 40);

    final second = await _freshState();
    expect(second.gold, 40);
    expect(second.isOwned('weapon_bow'), isTrue);
    expect(second.isOwned('top_hoodie'), isTrue);
    expect(second.equippedId(ShopCategory.weapon), 'weapon_bow');
    expect(second.equippedId(ShopCategory.top), 'top_hoodie');
    expect(second.equippedId(ShopCategory.bottom), isNull);
  });

  test('ShopCategory has exactly three values and ten items', () {
    expect(ShopCategory.values, [
      ShopCategory.top,
      ShopCategory.bottom,
      ShopCategory.weapon,
    ]);
    expect(ShopCatalog.items, hasLength(10));
    for (final category in ShopCategory.values) {
      final expected = category == ShopCategory.weapon ? 4 : 3;
      expect(ShopCatalog.byCategory(category), hasLength(expected));
    }
    expect(ShopCatalog.contains('bg_clear_sky'), isFalse);
  });

  test('old saves with background ids and key are ignored', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.shopOwned: jsonEncode([
        'weapon_bow',
        'bg_clear_sky',
        'bg_default_sky',
        'bg_snow_island',
        'bg_autumn_island',
      ]),
      StorageKeys.shopEquipped: jsonEncode({
        'weapon': 'weapon_bow',
        'background': 'bg_clear_sky',
        'top': 'bg_jungle_island',
        'bottom': 'bg_autumn_island',
      }),
    });

    final state = AppState();
    await state.init();
    expect(state.ownedIds, {'weapon_bow'});
    expect(state.isOwned('bg_clear_sky'), isFalse);
    expect(state.isOwned('bg_default_sky'), isFalse);
    expect(state.equippedId(ShopCategory.weapon), 'weapon_bow');
    expect(state.equippedId(ShopCategory.top), isNull);
    expect(state.equippedId(ShopCategory.bottom), isNull);
  });
}
