import 'dart:async';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import 'character_layers.dart';

/// Stacks hero sheets on one integer-scaled canvas.
///
/// Layers share one frame index. A decoded sheet one frame wide stays still,
/// and a missing asset draws nothing. The canvas is bottom-centered and is
/// never scaled down to fit a narrow slot.
class LayeredCharacter extends StatefulWidget {
  const LayeredCharacter({
    super.key,
    required this.layers,
    this.scale = AppSpacing.heroPreviewScale,
  }) : assert(scale >= 1);

  final List<CharacterLayer> layers;

  /// Integer multiplier from source pixels to logical pixels.
  final int scale;

  @override
  State<LayeredCharacter> createState() => _LayeredCharacterState();
}

class _DecodedLayer {
  const _DecodedLayer({
    required this.image,
    required this.sourceTop,
    required this.frameCount,
  });

  final ui.Image image;
  final int sourceTop;
  final int frameCount;
}

class _LayeredCharacterState extends State<LayeredCharacter> {
  List<_DecodedLayer> _decoded = const [];
  Timer? _clock;
  DateTime? _clockStartedAt;
  int _frame = 0;
  int _loadGen = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load(widget.layers));
  }

  @override
  void didUpdateWidget(LayeredCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameLayers(oldWidget.layers, widget.layers)) {
      unawaited(_load(widget.layers));
    }
  }

  @override
  void dispose() {
    _loadGen++;
    _clock?.cancel();
    _release(_decoded);
    super.dispose();
  }

  bool _sameLayers(List<CharacterLayer> a, List<CharacterLayer> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].assetPath != b[i].assetPath ||
          a[i].sourceTop != b[i].sourceTop) {
        return false;
      }
    }
    return true;
  }

  Future<void> _load(List<CharacterLayer> layers) async {
    final gen = ++_loadGen;
    final next = <_DecodedLayer>[];
    var animate = false;
    try {
      for (final layer in layers) {
        final image = await _decode(layer.assetPath);
        if (!mounted || gen != _loadGen) {
          image?.dispose();
          _release(next);
          return;
        }
        if (image == null) continue;
        final frames = image.width ~/ AppSpacing.heroFrameSize;
        if (frames <= 0) {
          image.dispose();
          continue;
        }
        if (frames > 1) animate = true;
        next.add(
          _DecodedLayer(
            image: image,
            sourceTop: layer.sourceTop,
            frameCount: frames,
          ),
        );
      }
    } catch (error) {
      debugPrint('Character layer load failed: $error');
      _release(next);
      return;
    }
    if (!mounted || gen != _loadGen) {
      _release(next);
      return;
    }
    final previous = _decoded;
    setState(() {
      _decoded = next;
      if (!animate) _frame = 0;
    });
    _release(previous);
    _syncClock(animate);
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
      debugPrint('Skipping character layer $path: $error');
      return null;
    }
  }

  void _syncClock(bool animate) {
    if (!animate) {
      _clock?.cancel();
      _clock = null;
      _clockStartedAt = null;
      return;
    }
    // The shop branch sits under a TickerMode that is off outside Home, so an
    // AnimationController would not blink while this preview is on screen.
    _clockStartedAt ??= clock.now();
    _clock ??= Timer.periodic(AppDurations.heroIdleFrame, _onClock);
  }

  void _onClock(Timer timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }
    final started = _clockStartedAt;
    if (started == null) return;
    final elapsedMs = clock.now().difference(started).inMilliseconds;
    final next =
        (elapsedMs ~/ AppDurations.heroIdleFrame.inMilliseconds) %
        AppSpacing.heroIdleFrameCount;
    if (next == _frame) return;
    setState(() => _frame = next);
  }

  void _release(List<_DecodedLayer> layers) {
    for (final layer in layers) {
      layer.image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = (AppSpacing.heroFrameSize * widget.scale).toDouble();
    return SizedBox.expand(
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minWidth: display,
        maxWidth: display,
        minHeight: display,
        maxHeight: display,
        child: CustomPaint(
          willChange: _clock != null,
          painter: _HeroLayerPainter(
            layers: _decoded,
            frame: _frame,
            scale: widget.scale,
          ),
          child: SizedBox(width: display, height: display),
        ),
      ),
    );
  }
}

class _HeroLayerPainter extends CustomPainter {
  const _HeroLayerPainter({
    required this.layers,
    required this.frame,
    required this.scale,
  });

  final List<_DecodedLayer> layers;
  final int frame;
  final int scale;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    final frameSize = AppSpacing.heroFrameSize;
    for (final layer in layers) {
      final index = characterSheetFrame(frame, layer.frameCount);
      final image = layer.image;
      final src = Rect.fromLTWH(
        (index * frameSize).toDouble(),
        0,
        frameSize.toDouble(),
        image.height.toDouble(),
      );
      final dest = Rect.fromLTWH(
        0,
        (layer.sourceTop * scale).toDouble(),
        (frameSize * scale).toDouble(),
        (image.height * scale).toDouble(),
      );
      canvas.drawImageRect(image, src, dest, paint);
    }
  }

  @override
  bool shouldRepaint(_HeroLayerPainter oldDelegate) {
    return oldDelegate.frame != frame ||
        oldDelegate.scale != scale ||
        oldDelegate.layers != layers;
  }
}
