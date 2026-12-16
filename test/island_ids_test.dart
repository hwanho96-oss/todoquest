import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/theme/art_assets.dart';

void main() {
  test('legacy island ids map to the new islands', () {
    expect(ArtAssets.normalizeIslandId('desert'), 'beach');
    expect(ArtAssets.normalizeIslandId('jungle'), 'green');
    expect(ArtAssets.normalizeIslandId('forest'), 'volcano');
    expect(ArtAssets.normalizeIslandId('snow'), 'snow');
    expect(ArtAssets.normalizeIslandId('volcano'), 'volcano');
  });

  test('unknown or missing island id falls back to beach', () {
    expect(ArtAssets.normalizeIslandId('moon'), 'beach');
    expect(ArtAssets.normalizeIslandId(null), 'beach');
    expect(ArtAssets.chapterNumberForIsland('forest'), 3);
  });

  test('every island has a foot point and frame paths', () {
    for (final id in ArtAssets.islandIds) {
      expect(AppSpacing.islandHeroFeet[id], isA<Offset>());
      expect(ArtAssets.islandFramePaths(id), isNotEmpty);
    }
    expect(ArtAssets.islandFramePaths('beach'), hasLength(5));
    expect(ArtAssets.islandFramePaths('volcano'), hasLength(1));
  });
}
