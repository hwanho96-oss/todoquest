import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import 'island_events.dart';
import 'island_frame_cache.dart';

/// Animated island: loop sheet, island layers, then the event-only layer.
///
/// Every sheet cell is the same 200×200 canvas, so all layers fill the same
/// rect. The size comes from the parent and should be an integer multiple of
/// 200 so the pixels stay sharp.
///
/// One [Ticker] drives the looping layers (frame = elapsed ÷ 100ms), so they
/// pause with the tab's TickerMode. Random events run on Timers, which do not
/// follow TickerMode, so they are stopped and restarted by hand.
class IslandArt extends StatefulWidget {
  const IslandArt({super.key, required this.islandId});

  final String islandId;

  @override
  State<IslandArt> createState() => _IslandArtState();
}

class _IslandArtState extends State<IslandArt>
    with SingleTickerProviderStateMixin {
  List<String> _paths = const [];
  String? _peekPath;
  final Map<String, ui.Image> _images = {};
  late IslandEvents _events;
  late final Ticker _ticker;
  int _loopFrame = 0;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    _bind();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncActive(TickerMode.valuesOf(context).enabled);
  }

  @override
  void didUpdateWidget(IslandArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.islandId != widget.islandId) _bind();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _events.dispose();
    super.dispose();
  }

  void _syncActive(bool enabled) {
    if (enabled == _active) return;
    _active = enabled;
    if (enabled) {
      _events.start();
    } else {
      _events.stop();
    }
  }

  void _bind() {
    final id = widget.islandId;
    _paths = [
      ...ArtAssets.islandFramePaths(id),
      ?ArtAssets.islandPeekLayerPath(id),
    ];
    _peekPath = ArtAssets.islandPeekLayerPath(id);
    _images.clear();
    if (_active) _events.dispose();
    _events = IslandEvents(islandId: id, onChanged: _onEventChanged);
    if (_active) _events.start();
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

  void _onTick(Duration elapsed) {
    final frame =
        elapsed.inMilliseconds ~/
        AppDurations.islandFrameDuration.inMilliseconds;
    if (frame == _loopFrame) return;
    setState(() => _loopFrame = frame);
  }

  void _onEventChanged() {
    if (mounted) setState(() {});
  }

  /// Image + frame per visible layer, back-to-front.
  List<_DrawnLayer> _drawnLayers() {
    final layers = <_DrawnLayer>[];
    for (final path in _paths) {
      final image = _images[path];
      if (image == null) continue;
      final int frame;
      if (path == _peekPath) {
        final peek = _events.penguinFrame;
        if (peek == null) continue; // resting penguin is not drawn at all
        frame = peek;
      } else {
        final cells = image.width ~/ AppSpacing.islandFramePx;
        frame = _events.frameOf(path) ?? (cells <= 0 ? 0 : _loopFrame % cells);
      }
      layers.add(_DrawnLayer(image, frame));
    }
    return layers;
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _IslandArtPainter(_drawnLayers()),
    );
  }
}

class _DrawnLayer {
  const _DrawnLayer(this.image, this.frame);

  final ui.Image image;
  final int frame;
}

class _IslandArtPainter extends CustomPainter {
  const _IslandArtPainter(this.layers);

  final List<_DrawnLayer> layers;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    final dest = Offset.zero & size;
    const edge = AppSpacing.islandFramePx;
    for (final layer in layers) {
      final src = Rect.fromLTWH(
        (layer.frame * edge).toDouble(),
        0,
        edge.toDouble(),
        edge.toDouble(),
      );
      canvas.drawImageRect(layer.image, src, dest, paint);
    }
  }

  @override
  bool shouldRepaint(_IslandArtPainter oldDelegate) {
    if (oldDelegate.layers.length != layers.length) return true;
    for (var i = 0; i < layers.length; i++) {
      final a = oldDelegate.layers[i];
      final b = layers[i];
      if (a.image != b.image || a.frame != b.frame) return true;
    }
    return false;
  }
}
