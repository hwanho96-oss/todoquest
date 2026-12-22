import 'dart:ui';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Isometric floor diamond and wall layout for the My Home diorama.
class MyHomeRoomGeometry {
  const MyHomeRoomGeometry(this.size);

  final Size size;

  Offset get floorBack =>
      Offset(size.width / 2, size.height * AppSpacing.myHomeFloorBackFactor);

  Offset get floorLeft =>
      Offset(0, size.height * AppSpacing.myHomeFloorSideFactor);

  Offset get floorRight =>
      Offset(size.width, size.height * AppSpacing.myHomeFloorSideFactor);

  Offset get floorFront =>
      Offset(size.width / 2, size.height * AppSpacing.myHomeFloorFrontFactor);

  /// Screen position of normalized floor coordinates [u], [v].
  Offset floorPoint(double u, double v) {
    final back = floorBack;
    final toLeft = floorLeft - back;
    final toRight = floorRight - back;
    return back + toLeft * u + toRight * v;
  }

  /// Converts a screen [point] into clamped floor coordinates.
  ({double u, double v}) floorCoords(Offset point) {
    final back = floorBack;
    final a = floorLeft - back;
    final b = floorRight - back;
    final p = point - back;
    final det = a.dx * b.dy - a.dy * b.dx;
    if (det == 0) {
      return (u: MyHomeFurniture.minCoord, v: MyHomeFurniture.minCoord);
    }
    final u = (p.dx * b.dy - p.dy * b.dx) / det;
    final v = (a.dx * p.dy - a.dy * p.dx) / det;
    return (u: MyHomeFurniture.clampCoord(u), v: MyHomeFurniture.clampCoord(v));
  }

  /// Wardrobe bounds on the right wall, used for painting and tapping.
  Rect get wardrobeRect {
    final width = size.width * AppSpacing.myHomeWardrobeWidthFactor;
    final height = size.height * AppSpacing.myHomeWardrobeHeightFactor;
    final center = Offset(
      size.width * 0.74,
      (size.height * AppSpacing.myHomeFloorBackFactor +
              size.height * AppSpacing.myHomeFloorSideFactor) /
          2,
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
  });

  final Color leftWall;
  final Color rightWall;
  final Color floor;
  final Color floorEdge;

  static MyHomeThemeColors of(String id) {
    switch (id) {
      case MyHomeFurniture.oceanBreeze:
        return const MyHomeThemeColors(
          leftWall: AppColors.myHomeOceanLeftWall,
          rightWall: AppColors.myHomeOceanRightWall,
          floor: AppColors.myHomeOceanFloor,
          floorEdge: AppColors.myHomeOceanFloorEdge,
        );
      case MyHomeFurniture.forestCabin:
        return const MyHomeThemeColors(
          leftWall: AppColors.myHomeForestLeftWall,
          rightWall: AppColors.myHomeForestRightWall,
          floor: AppColors.myHomeForestFloor,
          floorEdge: AppColors.myHomeForestFloorEdge,
        );
      default:
        return const MyHomeThemeColors(
          leftWall: AppColors.myHomeWarmLeftWall,
          rightWall: AppColors.myHomeWarmRightWall,
          floor: AppColors.myHomeWarmFloor,
          floorEdge: AppColors.myHomeWarmFloorEdge,
        );
    }
  }
}
