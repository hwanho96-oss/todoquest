import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

/// Pixel squares of light that scatter upward while a monster is purified.
class PurifyParticles extends StatelessWidget {
  const PurifyParticles({
    super.key,
    required this.progress,
    required this.scale,
    required this.origin,
    required this.width,
    required this.height,
  });

  /// 0 at the start of purification, 1 at the end.
  final double progress;
  final int scale;

  /// Top-left of the monster frame, in source pixels on the island.
  final Offset origin;
  final int width;
  final int height;

  static const List<Color> _colors = [
    AppColors.gold,
    AppColors.skyFallback,
    AppColors.white,
  ];

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      key: const ValueKey('purify-particles'),
      painter: _ParticlePainter(
        progress: progress.clamp(0.0, 1.0),
        scale: scale,
        origin: origin,
        width: width,
        height: height,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  const _ParticlePainter({
    required this.progress,
    required this.scale,
    required this.origin,
    required this.width,
    required this.height,
  });

  final double progress;
  final int scale;
  final Offset origin;
  final int width;
  final int height;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(width + height);
    final paint = Paint()..isAntiAlias = false;
    final sizeRange =
        AppSpacing.purifyParticleMaxSize - AppSpacing.purifyParticleMinSize + 1;
    for (var i = 0; i < AppSpacing.purifyParticleCount; i++) {
      final startX = origin.dx + random.nextDouble() * width;
      final startY = origin.dy + random.nextDouble() * height;
      final drift =
          (random.nextDouble() * 2 - 1) * AppSpacing.purifyParticleSpread;
      final rise =
          AppSpacing.purifyParticleRise * (0.5 + random.nextDouble() * 0.5);
      final edge = AppSpacing.purifyParticleMinSize + random.nextInt(sizeRange);
      final delay = random.nextDouble() * 0.3;
      final local = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final x = ((startX + drift * local) * scale).roundToDouble();
      final y = ((startY - rise * local) * scale).roundToDouble();
      final side = (edge * scale).toDouble();
      paint.color = PurifyParticles._colors[i % PurifyParticles._colors.length]
          .withValues(alpha: 1 - local);
      canvas.drawRect(Rect.fromLTWH(x, y, side, side), paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.origin != origin ||
      oldDelegate.scale != scale;
}
