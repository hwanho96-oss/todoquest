import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'my_home_room_geometry.dart';

/// Wall thickness, base slab, outline, and shadow around the My Home room.
///
/// Everything is painted outside the room bounds, so it only comes into view
/// when the camera zooms out past the room edges.
class MyHomeDioramaFrame extends StatelessWidget {
  const MyHomeDioramaFrame({super.key, required this.themeId});

  final String themeId;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: MyHomeDioramaFramePainter(MyHomeThemeColors.of(themeId)),
      ),
    );
  }
}

/// Paints the diorama box behind the room.
class MyHomeDioramaFramePainter extends CustomPainter {
  const MyHomeDioramaFramePainter(this.colors);

  final MyHomeThemeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    const wall = AppSpacing.myHomeDioramaWallThickness;
    const base = AppSpacing.myHomeDioramaBaseHeight;
    const line = AppSpacing.myHomeDioramaOutlineWidth;
    final cornerX = MyHomeRoomGeometry(size).cornerX;
    final box = Rect.fromLTRB(-wall, -wall, size.width + wall, size.height);
    final slab = Rect.fromLTRB(
      box.left - line,
      size.height,
      box.right + line,
      size.height + base,
    );

    _paintShadow(canvas, box.expandToInclude(slab));

    Paint fill(Color color) => Paint()
      ..color = color
      ..isAntiAlias = false;
    Color shaded(Color color) =>
        Color.alphaBlend(AppColors.myHomeDioramaShade, color);

    // Outlines are filled rects one step larger than each part.
    final outline = fill(colors.dioramaOutline);
    canvas.drawRect(box.inflate(line), outline);
    canvas.drawRect(slab.inflate(line), outline);

    // Cut faces of the left and right walls, split where the walls meet.
    canvas.drawRect(
      Rect.fromLTRB(box.left, box.top, cornerX, box.bottom),
      fill(shaded(colors.leftWall)),
    );
    canvas.drawRect(
      Rect.fromLTRB(cornerX, box.top, box.right, box.bottom),
      fill(shaded(colors.rightWall)),
    );
    canvas.drawRect(
      Rect.fromLTWH(cornerX - line / 2, box.top, line, wall),
      outline,
    );
    // Inner edge between the wall thickness and the room.
    canvas.drawRect((Offset.zero & size).inflate(line / 2), outline);

    canvas.drawRect(slab, fill(shaded(colors.floorEdge)));
    canvas.drawRect(
      Rect.fromLTWH(slab.left, slab.top, slab.width, line),
      fill(colors.floorEdge),
    );
  }

  void _paintShadow(Canvas canvas, Rect body) {
    const drop = AppSpacing.myHomeDioramaShadowDrop;
    canvas.drawRect(
      body.shift(const Offset(0, drop)),
      Paint()
        ..color = AppColors.myHomeDioramaShadow
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          AppSpacing.myHomeDioramaShadowBlur,
        ),
    );
  }

  @override
  bool shouldRepaint(MyHomeDioramaFramePainter oldDelegate) =>
      oldDelegate.colors != colors;
}
