import '../theme/app_spacing.dart';

/// Footprint in grid tiles and sprite size of one My Home furniture item.
class MyHomeFurnitureSpec {
  const MyHomeFurnitureSpec({
    required this.gridCols,
    required this.gridRows,
    this.sourceWidth,
    this.sourceHeight,
    this.pixelScale,
  });

  /// Occupied tiles along the left wall direction e1.
  final int gridCols;

  /// Occupied tiles along the right wall direction e2.
  final int gridRows;

  /// Source sprite width in pixels, for sprite furniture.
  final double? sourceWidth;

  /// Source sprite height in pixels, for sprite furniture.
  final double? sourceHeight;

  /// Pixel scale applied to the sprite source size.
  final double? pixelScale;

  /// Footprint and sprite size registered for furniture [id].
  static MyHomeFurnitureSpec of(String id) {
    switch (id) {
      case MyHomeFurniture.wardrobeId:
        return const MyHomeFurnitureSpec(
          gridCols: 1,
          gridRows: 2,
          sourceWidth: AppSpacing.myHomeWardrobeSourceWidth,
          sourceHeight: AppSpacing.myHomeWardrobeSourceHeight,
          pixelScale: AppSpacing.myHomeWardrobePixelScale * 1.0,
        );
      case MyHomeFurniture.weaponRackId:
        return const MyHomeFurnitureSpec(
          gridCols: 2,
          gridRows: 1,
          sourceWidth: AppSpacing.myHomeWardrobeSourceWidth,
          sourceHeight: AppSpacing.myHomeWardrobeSourceHeight,
          pixelScale: AppSpacing.myHomeWardrobePixelScale * 1.0,
        );
      case MyHomeFurniture.lampId:
        return const MyHomeFurnitureSpec(
          gridCols: 1,
          gridRows: 1,
          sourceWidth: AppSpacing.myHomeLampSourceWidth,
          sourceHeight: AppSpacing.myHomeLampSourceHeight,
          pixelScale: AppSpacing.myHomeLampPixelScale * 1.0,
        );
      default:
        return const MyHomeFurnitureSpec(gridCols: 1, gridRows: 1);
    }
  }
}

/// Temporary furniture placed on the My Home isometric floor.
///
/// [u] and [v] are normalized coordinates inside the floor diamond, each in
/// `0.0 ~ 1.0`. [u] runs toward the left corner and [v] toward the right.
class MyHomeFurniture {
  const MyHomeFurniture({
    required this.id,
    required this.name,
    required this.placed,
    required this.u,
    required this.v,
  });

  static const double minCoord = 0.08;
  static const double maxCoord = 0.92;

  static const String chairId = 'chair';
  static const String sofaId = 'sofa';
  static const String tvId = 'tv';
  static const String plantId = 'plant';
  static const String wardrobeId = 'wardrobe';
  static const String lampId = 'lamp';
  static const String weaponRackId = 'weapon_rack';

  /// Room background themes offered in the background tab.
  static const String warmWood = 'warm_wood';
  static const String oceanBreeze = 'ocean_breeze';
  static const String forestCabin = 'forest_cabin';
  static const List<String> themeIds = [warmWood, oceanBreeze, forestCabin];

  final String id;
  final String name;
  final bool placed;
  final double u;
  final double v;

  /// Keeps [value] inside the draggable floor range.
  static double clampCoord(double value) {
    if (value.isNaN) return minCoord;
    return value.clamp(minCoord, maxCoord).toDouble();
  }

  /// First-launch catalog: chair, sofa, wardrobe, lamp, and weapon rack start placed.
  static List<MyHomeFurniture> defaultCatalog() => const [
    MyHomeFurniture(id: chairId, name: '의자', placed: true, u: 0.68, v: 0.30),
    MyHomeFurniture(id: sofaId, name: '소파', placed: true, u: 0.30, v: 0.62),
    MyHomeFurniture(id: tvId, name: 'TV', placed: false, u: 0.24, v: 0.28),
    MyHomeFurniture(id: plantId, name: '화분', placed: false, u: 0.72, v: 0.70),
    MyHomeFurniture(id: wardrobeId, name: '옷장', placed: true, u: 0.80, v: 0.08),
    MyHomeFurniture(id: lampId, name: '스탠드 조명', placed: true, u: 0.58, v: 0.08),
    MyHomeFurniture(
      id: weaponRackId,
      name: '무기저장고',
      placed: true,
      u: 0.22,
      v: 0.14,
    ),
  ];

  MyHomeFurniture copyWith({bool? placed, double? u, double? v}) {
    return MyHomeFurniture(
      id: id,
      name: name,
      placed: placed ?? this.placed,
      u: u ?? this.u,
      v: v ?? this.v,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'placed': placed,
    'u': u,
    'v': v,
  };

  static MyHomeFurniture? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String) return null;
    final defaults = defaultCatalog().where((item) => item.id == id);
    if (defaults.isEmpty) return null;
    final base = defaults.first;
    final name = json['name'];
    final placed = json['placed'];
    final u = json['u'];
    final v = json['v'];
    return MyHomeFurniture(
      id: id,
      name: name is String && name.isNotEmpty ? name : base.name,
      placed: placed is bool ? placed : base.placed,
      u: clampCoord(u is num ? u.toDouble() : base.u),
      v: clampCoord(v is num ? v.toDouble() : base.v),
    );
  }
}
