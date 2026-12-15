import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/shop_category.dart';
import 'package:todoquest/models/shop_item.dart';
import 'package:todoquest/state/shop_catalog.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/character/character_layers.dart';

void main() {
  group('resolveCharacterLayers', () {
    const bottom = ShopItem(
      id: 'bottom',
      category: ShopCategory.bottom,
      nameKey: 'bottom',
      price: 1,
      wearSheetPath: 'bottom.png',
    );
    const top = ShopItem(
      id: 'top',
      category: ShopCategory.top,
      nameKey: 'top',
      price: 1,
      wearSheetPath: 'top.png',
    );

    test('order, skipped nulls, weapon body override, shadow offset 52', () {
      const weapon = ShopItem(
        id: 'staff',
        category: ShopCategory.weapon,
        nameKey: 'staff',
        price: 1,
        wearSheetPath: 'weapon.png',
        fistSheetPath: 'fist.png',
        bodySheetOverridePath: 'staff_body.png',
      );
      const bareBottom = ShopItem(
        id: 'bare_bottom',
        category: ShopCategory.bottom,
        nameKey: 'bare_bottom',
        price: 1,
      );

      final layers = resolveCharacterLayers(
        shadowPath: 'shadow.png',
        bodySheetPath: 'body.png',
        bottom: bareBottom,
        top: top,
        weapon: weapon,
      );

      expect(AppSpacing.heroShadowSourceTop, 52);
      expect(layers.map((layer) => layer.assetPath).toList(), [
        'shadow.png',
        'staff_body.png',
        'top.png',
        'weapon.png',
        'fist.png',
      ]);
      expect(layers.first.sourceTop, 52);
      for (final layer in layers.skip(1)) {
        expect(layer.sourceTop, 0);
      }

      final dressed = resolveCharacterLayers(
        shadowPath: 'shadow.png',
        bodySheetPath: 'body.png',
        bottom: bottom,
        top: top,
        weapon: weapon,
      );
      expect(dressed.map((layer) => layer.assetPath).toList(), [
        'shadow.png',
        'staff_body.png',
        'bottom.png',
        'top.png',
        'weapon.png',
        'fist.png',
      ]);
    });

    test('empty wear paths are skipped', () {
      const weapon = ShopItem(
        id: 'sword',
        category: ShopCategory.weapon,
        nameKey: 'sword',
        price: 1,
        wearSheetPath: '',
        fistSheetPath: 'fist.png',
      );
      final layers = resolveCharacterLayers(
        shadowPath: 'shadow.png',
        bodySheetPath: 'body.png',
        weapon: weapon,
      );
      expect(layers.map((layer) => layer.assetPath).toList(), [
        'shadow.png',
        'body.png',
        'fist.png',
      ]);
    });
  });

  test('shorter sheets wrap and a single frame stays put', () {
    expect(characterSheetFrame(0, 1), 0);
    expect(characterSheetFrame(7, 1), 0);
    expect(characterSheetFrame(3, 10), 3);
    expect(characterSheetFrame(10, 10), 0);
    expect(characterSheetFrame(4, 3), 1);
  });

  test('catalog weapons use male sword and bow sheets', () {
    final wood = ShopCatalog.byId('weapon_wood_sword')!;
    final knight = ShopCatalog.byId('weapon_knight_sword')!;
    final bow = ShopCatalog.byId('weapon_bow')!;

    expect(wood.wearSheetPath, ArtAssets.heroWeaponSwordPath);
    expect(wood.fistSheetPath, ArtAssets.heroFistSwordMalePath);
    expect(wood.bodySheetOverridePath, isNull);
    expect(knight.wearSheetPath, ArtAssets.heroWeaponSwordPath);
    expect(knight.fistSheetPath, ArtAssets.heroFistSwordMalePath);
    expect(bow.wearSheetPath, ArtAssets.heroWeaponBowPath);
    expect(bow.fistSheetPath, ArtAssets.heroFistBowMalePath);
    expect(bow.bodySheetOverridePath, isNull);
    expect(ShopCatalog.byId('top_white_tee')!.wearSheetPath, isNull);
    expect(ShopCatalog.byId('bottom_jeans')!.wearSheetPath, isNull);

    final swordLayers = resolveCharacterLayers(
      shadowPath: ArtAssets.heroShadowPath,
      bodySheetPath: ArtAssets.heroMaleIdlePath,
      weapon: wood,
    );
    expect(swordLayers.map((layer) => layer.assetPath).toList(), [
      ArtAssets.heroShadowPath,
      ArtAssets.heroMaleIdlePath,
      ArtAssets.heroWeaponSwordPath,
      ArtAssets.heroFistSwordMalePath,
    ]);

    expect(ArtAssets.heroFemaleIdlePath, endsWith('hero_f_idle_10f.png'));
    expect(
      ArtAssets.heroFemaleIdleStaffPath,
      endsWith('hero_f_idle_staff_10f_g45.png'),
    );
    expect(
      ArtAssets.heroMaleIdleStaffPath,
      endsWith('hero_m_idle_staff_10f_g45.png'),
    );
    expect(ArtAssets.heroFistSwordFemalePath, endsWith('fist_sword_f_64.png'));
    expect(ArtAssets.heroFistBowFemalePath, endsWith('fist_bow_f_64.png'));
  });
}
