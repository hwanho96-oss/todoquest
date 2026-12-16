import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/art_assets.dart';
import 'island_frame_cache.dart';

/// Island loop + its animated layers, frame 0 only, stacked on one canvas.
///
/// Every sheet cell is the same 200×200 canvas, so all layers fill the same
/// rect. The size comes from the parent and should be an integer multiple of
/// 200 so the pixels stay sharp.
class IslandArt extends StatefulWidget {
  const IslandArt({super.key, required this.islandId});

  final String islandId;

  @override
  State<IslandArt> createState() => _IslandArtState();
}

class _IslandArtState extends State<IslandArt> {
  List<String> _paths = const [];
  final Map<String, ui.Image> _images = {};

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(IslandArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.islandId != widget.islandId) _bind();
  }

  void _bind() {
    _paths = ArtAssets.islandFramePaths(widget.islandId);
    _images.clear();
    for (final path in _paths) {
      final cached = IslandFrameCache.peek(path);
      if (cached != null) {
        _images[path] = cached;
        continue;
      }
      IslandFrameCache.load(path).then((image) {
        if (!mounted || image == null || !_paths.contains(path)) return;
        setState(() => _images[path] = image);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _IslandArtPainter([for (final path in _paths) _images[path]]),
    );
  }
}

class _IslandArtPainter extends CustomPainter {
  const _IslandArtPainter(this.layers);

  /// Back-to-front; null entries are still loading or missing.
  final List<ui.Image?> layers;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    final dest = Offset.zero & size;
    for (final image in layers) {
      if (image == null) continue;
      final src = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      canvas.drawImageRect(image, src, dest, paint);
    }
  }

  @override
  bool shouldRepaint(_IslandArtPainter oldDelegate) {
    if (oldDelegate.layers.length != layers.length) return true;
    for (var i = 0; i < layers.length; i++) {
      if (oldDelegate.layers[i] != layers[i]) return true;
    }
    return false;
  }
}
