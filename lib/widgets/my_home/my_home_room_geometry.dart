import 'dart:ui';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Two walls and a full-width floor for the three-sided My Home diorama.
class MyHomeRoomGeometry {
  const MyHomeRoomGeometry(this.size, {Size? viewportSize})
    : viewportSize = viewportSize ?? size;

  /// World size of the room. This can be larger than the visible viewport.
  final Size size;

  /// Visible viewport used to size characters, furniture, and the wardrobe.
  final Size viewportSize;

  /// Room world size that extends beyond [viewport].
  static Size worldSizeFor(Size viewport) {
    return Size(
      viewport.width * AppSpacing.myHomeWorldScale,
      viewport.height * AppSpacing.myHomeWorldScale,
    );
  }

  /// Inner corner x / screen width, where the two walls meet.
  static const double cornerXFactor = 0.68;

  /// Inner corner y / screen height.
  static const double cornerYFactor = 0.28;

  /// Bottom of the left wall at the left screen edge / screen height.
  static const double leftWallBottomFactor = 0.44;

  /// Bottom of the right wall at the right screen edge / screen height.
  static const double rightWallBottomFactor = 0.36;

  /// Top of the floating bottom bar / screen height (805 / 874).
  static const double bottomBarTopFactor = 805 / 874;

  /// Horizontal center of the wardrobe inside the right wall / screen width.
  static const double wardrobeCenterXFactor = 0.84;

  /// Vertical center of the wardrobe on the right wall / screen height.
  static const double wardrobeCenterYFactor = 0.16;

  double get cornerX => size.width * cornerXFactor;

  double get cornerY => size.height * cornerYFactor;

  double get leftWallBottomY => size.height * leftWallBottomFactor;

  double get rightWallBottomY => size.height * rightWallBottomFactor;

  Offset get corner => Offset(cornerX, cornerY);

  Offset get leftWallBottom => Offset(0, leftWallBottomY);

  Offset get rightWallBottom => Offset(size.width, rightWallBottomY);

  /// Y of the wall-floor boundary at horizontal position [x].
  double floorBoundaryY(double x) {
    if (size.width <= 0) return 0;
    if (x <= cornerX) {
      final t = cornerX == 0 ? 0.0 : (x / cornerX).clamp(0.0, 1.0);
      return leftWallBottomY + (cornerY - leftWallBottomY) * t;
    }
    final span = size.width - cornerX;
    final t = span == 0 ? 0.0 : ((x - cornerX) / span).clamp(0.0, 1.0);
    return cornerY + (rightWallBottomY - cornerY) * t;
  }

  double get actorWidth =>
      viewportSize.width * AppSpacing.myHomeActorWidthFactor;

  double get actorHeight =>
      viewportSize.height * AppSpacing.myHomeActorHeightFactor;

  double get _halfActorWidth => actorWidth / 2;

  /// Top of the low front wall along the bottom edge of the world.
  double get frontWallTopY =>
      size.height * (1 - AppSpacing.myHomeFrontWallHeightFactor);

  double get _minFootX => _halfActorWidth;

  double get _maxFootX => size.width - _halfActorWidth;

  /// Lowest foot position, just above the front wall.
  double get _maxFootY => frontWallTopY;

  /// Highest foot position, a small floor margin in front of the wall boundary.
  ///
  /// Furniture and the character may stand close to the back walls, so their
  /// upper parts can overlap the wall in front of it.
  double _minFootY(double x) {
    return floorBoundaryY(x) + AppSpacing.sm;
  }

  /// Maps [value] from the draggable range onto `0..1`.
  double _unit(double value) {
    final clamped = MyHomeFurniture.clampCoord(value);
    const span = MyHomeFurniture.maxCoord - MyHomeFurniture.minCoord;
    return (clamped - MyHomeFurniture.minCoord) / span;
  }

  /// Screen position of normalized floor coordinates [u], [v].
  ///
  /// [u] runs left to right and [v] runs from the wall toward the bottom.
  Offset floorPoint(double u, double v) {
    final x = _minFootX + (_maxFootX - _minFootX) * _unit(u);
    final top = _minFootY(x);
    final bottom = _maxFootY < top ? top : _maxFootY;
    final y = top + (bottom - top) * _unit(v);
    return Offset(x, y);
  }

  /// Converts a screen [point] into clamped floor coordinates.
  ({double u, double v}) floorCoords(Offset point) {
    final xSpan = _maxFootX - _minFootX;
    final uUnit = xSpan == 0 ? 0.0 : (point.dx - _minFootX) / xSpan;
    final x = _minFootX + xSpan * uUnit.clamp(0.0, 1.0);
    final top = _minFootY(x);
    final bottom = _maxFootY < top ? top : _maxFootY;
    final ySpan = bottom - top;
    final vUnit = ySpan == 0 ? 0.0 : (point.dy - top) / ySpan;
    const span = MyHomeFurniture.maxCoord - MyHomeFurniture.minCoord;
    final u = MyHomeFurniture.minCoord + uUnit * span;
    final v = MyHomeFurniture.minCoord + vUnit * span;
    return (u: MyHomeFurniture.clampCoord(u), v: MyHomeFurniture.clampCoord(v));
  }

  /// Wardrobe bounds on the right wall, used for painting and tapping.
  Rect get wardrobeRect {
    final width = viewportSize.width * AppSpacing.myHomeWardrobeWidthFactor;
    final height = viewportSize.height * AppSpacing.myHomeWardrobeHeightFactor;
    final center = Offset(
      size.width * wardrobeCenterXFactor,
      size.height * wardrobeCenterYFactor,
    );
    return Rect.fromCenter(center: center, width: width, height: height);
  }
}

/// Wall and floor colors for one My Home background theme.
class MyHomeThemeColors {
  const MyHomeThemeColors({
    required this.leftWall,
    required this.rightWall,
    required this.floor,
    required this.floorEdge,
    required this.backdrop,
    required this.dioramaOutline,
    this.seam = AppColors.myHomeOutline,
    this.baseboardOutline = AppColors.myHomeOutline,
    this.plankLine,
  });

  final Color leftWall;
  final Color rightWall;
  final Color floor;
  final Color floorEdge;

  /// Area around the room while the camera is zoomed out.
  final Color backdrop;

  /// Outer outline of the zoomed-out room.
  final Color dioramaOutline;

  /// Seam where the walls meet each other and the floor.
  final Color seam;

  /// Outline of the low front baseboard.
  final Color baseboardOutline;

  /// Diagonal floor plank lines, or null when the floor has none.
  final Color? plankLine;

  static MyHomeThemeColors of(String id) {
    switch (id) {
      case MyHomeFurniture.oceanBreeze:
        return const MyHomeThemeColors(
          leftWall: AppColors.myHomeOceanLeftWall,
          rightWall: AppColors.myHomeOceanRightWall,
          floor: AppColors.myHomeOceanFloor,
          floorEdge: AppColors.myHomeOceanFloorEdge,
          backdrop: AppColors.myHomeOceanBackdrop,
          dioramaOutline: AppColors.myHomeOceanDioramaOutline,
        );
      case MyHomeFurniture.forestCabin:
        return const MyHomeThemeColors(
          leftWall: AppColors.myHomeForestLeftWall,
          rightWall: AppColors.myHomeForestRightWall,
          floor: AppColors.myHomeForestFloor,
          floorEdge: AppColors.myHomeForestFloorEdge,
          backdrop: AppColors.myHomeForestBackdrop,
          dioramaOutline: AppColors.myHomeForestDioramaOutline,
        );
      default:
        return const MyHomeThemeColors(
          leftWall: AppColors.myHomeWarmLeftWall,
          rightWall: AppColors.myHomeWarmRightWall,
          floor: AppColors.myHomeWarmFloor,
          floorEdge: AppColors.myHomeWarmFloorEdge,
          backdrop: AppColors.myHomeWarmBackdrop,
          dioramaOutline: AppColors.myHomeWarmDioramaOutline,
          seam: AppColors.myHomeWarmCornerLine,
          baseboardOutline: AppColors.myHomeWarmBaseboardOutline,
          plankLine: AppColors.myHomeWarmPlankLine,
        );
    }
  }
}
