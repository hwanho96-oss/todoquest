import 'package:flutter/material.dart';

/// Shows one cell of a horizontal sprite sheet at an integer [scale].
class SpriteSheetFrame extends StatelessWidget {
  const SpriteSheetFrame({
    super.key,
    required this.assetPath,
    required this.frame,
    required this.frameCount,
    required this.frameWidth,
    required this.frameHeight,
    required this.scale,
  });

  final String assetPath;

  /// 0-based cell index.
  final int frame;
  final int frameCount;
  final int frameWidth;
  final int frameHeight;

  /// Integer multiplier from source pixels to logical pixels.
  final int scale;

  @override
  Widget build(BuildContext context) {
    final cellWidth = (frameWidth * scale).toDouble();
    final cellHeight = (frameHeight * scale).toDouble();
    return SizedBox(
      width: cellWidth,
      height: cellHeight,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: cellWidth * frameCount,
          maxWidth: cellWidth * frameCount,
          minHeight: cellHeight,
          maxHeight: cellHeight,
          child: Transform.translate(
            offset: Offset(-frame * cellWidth, 0),
            child: Image.asset(
              assetPath,
              width: cellWidth * frameCount,
              height: cellHeight,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
  }
}
