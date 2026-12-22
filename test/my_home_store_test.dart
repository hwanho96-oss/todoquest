import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';

Future<AppState> _freshState() async {
  final state = AppState();
  await state.init();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('first launch places chair and sofa and uses warm wood', () async {
    final state = await _freshState();
    expect(state.myHomeFurniture.map((item) => item.id), [
      'chair',
      'sofa',
      'tv',
      'plant',
      'wardrobe',
      'lamp',
      'weapon_rack',
    ]);
    expect(state.placedFurniture.map((item) => item.id), [
      'chair',
      'sofa',
      'wardrobe',
      'lamp',
      'weapon_rack',
    ]);
    expect(state.furnitureById('weapon_rack')!.u, closeTo(0.22, 0.0001));
    expect(state.furnitureById('weapon_rack')!.v, closeTo(0.14, 0.0001));
    expect(state.furnitureById('wardrobe')!.u, closeTo(0.80, 0.0001));
    expect(state.furnitureById('wardrobe')!.v, closeTo(0.08, 0.0001));
    expect(state.furnitureById('lamp')!.u, closeTo(0.58, 0.0001));
    expect(state.furnitureById('lamp')!.v, closeTo(0.08, 0.0001));
    expect(state.myHomeThemeId, MyHomeFurniture.warmWood);
  });

  test('toggling furniture placement is saved and restored', () async {
    final state = await _freshState();
    await state.toggleFurniturePlaced('tv');
    await state.toggleFurniturePlaced('chair');

    expect(state.furnitureById('tv')!.placed, isTrue);
    expect(state.furnitureById('chair')!.placed, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.myHomeState), isNotNull);

    final restored = await _freshState();
    expect(restored.furnitureById('tv')!.placed, isTrue);
    expect(restored.furnitureById('chair')!.placed, isFalse);
    expect(restored.furnitureById('sofa')!.placed, isTrue);
  });

  test('moving furniture saves coordinates and clamps them', () async {
    final state = await _freshState();
    await state.moveFurniture('chair', 0.4, 0.6);
    expect(state.furnitureById('chair')!.u, closeTo(0.4, 0.0001));
    expect(state.furnitureById('chair')!.v, closeTo(0.6, 0.0001));

    await state.moveFurniture('sofa', -0.5, 1.7);
    expect(state.furnitureById('sofa')!.u, MyHomeFurniture.minCoord);
    expect(state.furnitureById('sofa')!.v, MyHomeFurniture.maxCoord);

    final restored = await _freshState();
    expect(restored.furnitureById('chair')!.u, closeTo(0.4, 0.0001));
    expect(restored.furnitureById('chair')!.v, closeTo(0.6, 0.0001));
    expect(restored.furnitureById('sofa')!.u, MyHomeFurniture.minCoord);
    expect(restored.furnitureById('sofa')!.v, MyHomeFurniture.maxCoord);
  });

  test('stored coordinates outside the range are clamped on load', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.myHomeState: jsonEncode({
        'theme': MyHomeFurniture.oceanBreeze,
        'furniture': [
          {'id': 'chair', 'name': '의자', 'placed': true, 'u': 0.01, 'v': 0.99},
        ],
      }),
    });
    final state = await _freshState();
    expect(state.furnitureById('chair')!.u, MyHomeFurniture.minCoord);
    expect(state.furnitureById('chair')!.v, MyHomeFurniture.maxCoord);
    expect(state.furnitureById('sofa')!.placed, isTrue);
    expect(state.furnitureById('wardrobe')!.placed, isTrue);
    expect(state.furnitureById('wardrobe')!.u, closeTo(0.80, 0.0001));
    expect(state.furnitureById('lamp')!.placed, isTrue);
    expect(state.furnitureById('lamp')!.u, closeTo(0.58, 0.0001));
  });

  test('saved wardrobe and lamp positions survive reload', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.myHomeState: jsonEncode({
        'theme': MyHomeFurniture.warmWood,
        'furniture': [
          {
            'id': 'wardrobe',
            'name': '옷장',
            'placed': true,
            'u': 0.35,
            'v': 0.55,
          },
          {'id': 'lamp', 'name': '스탠드 조명', 'placed': false, 'u': 0.4, 'v': 0.4},
        ],
      }),
    });
    final state = await _freshState();
    expect(state.furnitureById('wardrobe')!.u, closeTo(0.35, 0.0001));
    expect(state.furnitureById('wardrobe')!.v, closeTo(0.55, 0.0001));
    expect(state.furnitureById('lamp')!.placed, isFalse);
    expect(state.furnitureById('weapon_rack')!.placed, isTrue);
    expect(state.furnitureById('weapon_rack')!.u, closeTo(0.22, 0.0001));
    expect(state.furnitureById('weapon_rack')!.v, closeTo(0.14, 0.0001));
    expect(state.furnitureById('chair')!.placed, isTrue);
  });

  test(
    'room background theme is saved and unknown themes are ignored',
    () async {
      final state = await _freshState();
      await state.setMyHomeTheme(MyHomeFurniture.forestCabin);
      expect(state.myHomeThemeId, MyHomeFurniture.forestCabin);

      await state.setMyHomeTheme('unknown_theme');
      expect(state.myHomeThemeId, MyHomeFurniture.forestCabin);

      final restored = await _freshState();
      expect(restored.myHomeThemeId, MyHomeFurniture.forestCabin);

      await restored.setMyHomeTheme(MyHomeFurniture.oceanBreeze);
      final again = await _freshState();
      expect(again.myHomeThemeId, MyHomeFurniture.oceanBreeze);
    },
  );

  test('broken saved state falls back to defaults', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.myHomeState: '{broken',
    });
    final state = await _freshState();
    expect(state.placedFurniture.map((item) => item.id), [
      'chair',
      'sofa',
      'wardrobe',
      'lamp',
      'weapon_rack',
    ]);
    expect(state.myHomeThemeId, MyHomeFurniture.warmWood);
  });
}
