import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import 'my_home_grid.dart';
import 'my_home_room_geometry.dart';

/// Loads the warm wood floor and wall tiles, then paints the My Home room.
class MyHomeRoomBackground extends StatefulWidget {
  const MyHomeRoomBackground({
    super.key,
    required this.themeId,
    required this.viewportSize,
  });

  final String themeId;
  final Size viewportSize;

  @override
  State<MyHomeRoomBackground> createState() => _MyHomeRoomBackgroundState();
}

class _MyHomeRoomBackgroundState extends State<MyHomeRoomBackground> {
  ui.Image? _floorTile;
  ui.Image? _wallTile;

  @override
  void initState() {
    super.initState();
    _loadTiles();
  }

  Future<ui.Image?> _decode(String path) async {
    try {
      final data = await rootBundle.load(path);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        return frame.image;
      } finally {
        codec.dispose();
      }
    } catch (error) {
      debugPrint('Skipping My Home tile $path: $error');
      return null;
    }
  }

  Future<void> _loadTiles() async {
    final floor = await _decode(ArtAssets.myHomeFloorWoodOakPath);
    final wall = await _decode(ArtAssets.myHomeWallCreamPlasterPath);
    if (!mounted) {
      floor?.dispose();
      wall?.dispose();
      return;
    }
    setState(() {
      _floorTile = floor;
      _wallTile = wall;
    });
  }

  @override
  void dispose() {
    _floorTile?.dispose();
    _wallTile?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: MyHomeRoomPainter(
        colors: MyHomeThemeColors.of(widget.themeId),
        viewportSize: widget.viewportSize,
        warmWood: widget.themeId == MyHomeFurniture.warmWood,
        floorTile: _floorTile,
        wallTile: _wallTile,
      ),
    );
  }
}

/// Draws the My Home room: two plain walls, the floor, and the front baseboard.
class MyHomeRoomPainter extends CustomPainter {
  const MyHomeRoomPainter({
    required this.colors,
    this.viewportSize,
    this.warmWood = false,
    this.floorTile,
    this.wallTile,
  });

  final MyHomeThemeColors colors;
  final Size? viewportSize;

  /// Whether the warm wood tiles may replace the flat colors and plank lines.
  final bool warmWood;
  final ui.Image? floorTile;
  final ui.Image? wallTile;

  bool get _useFloorTile => warmWood && floorTile != null;
  bool get _useWallTile => warmWood && wallTile != null;

  @override
  void paint(Canvas canvas, Size size) {
    final room = MyHomeRoomGeometry(size, viewportSize: viewportSize);
    final stroke = Paint()
      ..color = colors.seam
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeOutlineWidth
      ..strokeJoin = StrokeJoin.round;

    final corner = room.corner;
    final leftWall = Path()
      ..moveTo(0, 0)
      ..lineTo(corner.dx, 0)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(0, room.leftWallBottomY)
      ..close();
    final rightWall = Path()
      ..moveTo(corner.dx, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, room.rightWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..close();
    final floor = Path()
      ..moveTo(0, room.leftWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(size.width, room.rightWallBottomY)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawRect(Offset.zero & size, Paint()..color = colors.floor);
    canvas.drawPath(leftWall, Paint()..color = colors.leftWall);
    canvas.drawPath(rightWall, Paint()..color = colors.rightWall);
    if (_useWallTile) {
      _paintWallTile(canvas, leftWall, room.leftWallBottom, corner, false);
      _paintWallTile(canvas, rightWall, corner, room.rightWallBottom, true);
    }
    canvas.drawPath(floor, Paint()..color = colors.floor);
    if (_useFloorTile) {
      _paintFloorTile(canvas, floor, room);
    } else {
      _paintPlanks(canvas, room);
    }

    // Seams between the left wall, right wall, and floor.
    final seams = Path()
      ..moveTo(corner.dx, 0)
      ..lineTo(corner.dx, corner.dy)
      ..moveTo(0, room.leftWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(size.width, room.rightWallBottomY);
    canvas.drawPath(seams, stroke);

    _paintFrontWall(canvas, size, room);
  }

  /// Column-major matrix that maps image pixels onto canvas axes.
  Float64List _shaderMatrix(Offset origin, Offset axisX, Offset axisY) {
    final matrix = Matrix4.identity()
      ..setTranslationRaw(origin.dx, origin.dy, 0);
    matrix
      ..setEntry(0, 0, axisX.dx)
      ..setEntry(1, 0, axisX.dy)
      ..setEntry(0, 1, axisY.dx)
      ..setEntry(1, 1, axisY.dy);
    return matrix.storage;
  }

  Offset _unit(Offset vector) {
    final length = vector.distance;
    return length == 0 ? Offset.zero : vector / length;
  }

  /// Repeats the oak tile along the isometric floor axes inside [floor].
  void _paintFloorTile(Canvas canvas, Path floor, MyHomeRoomGeometry room) {
    final image = floorTile!;
    final grid = MyHomeGrid(room);
    final axisX = _unit(grid.e1);
    final axisY = _unit(grid.e2);
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false
      ..shader = ui.ImageShader(
        image,
        TileMode.repeated,
        TileMode.repeated,
        _shaderMatrix(room.corner, axisX, axisY),
        filterQuality: FilterQuality.none,
      );
    canvas.save();
    canvas.clipPath(floor);
    canvas.drawPath(floor, paint);
    canvas.restore();
  }

  /// Shears the plaster tile so its baseboard follows [start] to [end].
  void _paintWallTile(
    Canvas canvas,
    Path wall,
    Offset start,
    Offset end,
    bool shade,
  ) {
    final image = wallTile!;
    final axisX = _unit(end - start);
    const axisY = Offset(0, 1);
    final origin = Offset(start.dx, start.dy - image.height.toDouble());
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false
      ..shader = ui.ImageShader(
        image,
        TileMode.repeated,
        TileMode.clamp,
        _shaderMatrix(origin, axisX, axisY),
        filterQuality: FilterQuality.none,
      );
    canvas.save();
    canvas.clipPath(wall);
    canvas.drawPath(wall, paint);
    if (shade) {
      canvas.drawPath(
        wall,
        Paint()..color = AppColors.myHomeWarmRightWallShade,
      );
    }
    canvas.restore();
  }

  /// Wood plank lines parallel to the left wall, clipped to the floor.
  void _paintPlanks(Canvas canvas, MyHomeRoomGeometry room) {
    final color = colors.plankLine;
    if (color == null) return;
    final grid = MyHomeGrid(room);
    const range = MyHomeGrid.searchRange;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomePlankLineWidth;
    canvas.save();
    canvas.clipPath(grid.floorPolygon());
    for (var i = -range; i <= range; i++) {
      final row = i * AppSpacing.myHomePlankSpacingCells;
      canvas.drawLine(
        grid.pointAt(-range.toDouble(), row),
        grid.pointAt(range.toDouble(), row),
        paint,
      );
    }
    canvas.restore();
  }

  /// Low front baseboard along the bottom of the floor.
  void _paintFrontWall(Canvas canvas, Size size, MyHomeRoomGeometry room) {
    final stroke = Paint()
      ..color = colors.baseboardOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeOutlineWidth;
    final top = room.frontWallTopY;
    final band = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(band, Paint()..color = colors.floorEdge);
    canvas.drawLine(Offset(0, top), Offset(size.width, top), stroke);
    canvas.drawLine(
      Offset(0, size.height - AppSpacing.myHomeOutlineWidth / 2),
      Offset(size.width, size.height - AppSpacing.myHomeOutlineWidth / 2),
      stroke,
    );
  }

  @override
  bool shouldRepaint(MyHomeRoomPainter oldDelegate) {
    return oldDelegate.colors.leftWall != colors.leftWall ||
        oldDelegate.colors.rightWall != colors.rightWall ||
        oldDelegate.colors.floor != colors.floor ||
        oldDelegate.colors.floorEdge != colors.floorEdge ||
        oldDelegate.colors.seam != colors.seam ||
        oldDelegate.colors.plankLine != colors.plankLine ||
        oldDelegate.viewportSize != viewportSize ||
        oldDelegate.warmWood != warmWood ||
        oldDelegate.floorTile != floorTile ||
        oldDelegate.wallTile != wallTile;
  }
}
