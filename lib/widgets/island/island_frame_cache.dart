import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../theme/app_spacing.dart';

/// Frame 0 of each island sheet, cropped to one 200×200 cell.
///
/// Sheets are up to 9600 px wide, so only the first cell is kept. Cropped
/// images live for the whole app run, which lets island pages that are
/// rebuilt (selection mode, page swipes) draw on their first frame.
abstract final class IslandFrameCache {
  static final Map<String, ui.Image> _ready = {};
  static final Map<String, Future<ui.Image?>> _pending = {};

  /// The cropped frame if it has already been loaded.
  static ui.Image? peek(String path) => _ready[path];

  /// Loads and crops frame 0. Null when the asset is missing or broken.
  static Future<ui.Image?> load(String path) {
    final ready = _ready[path];
    if (ready != null) return Future.value(ready);
    return _pending[path] ??= _decode(path);
  }

  static Future<ui.Image?> _decode(String path) {
    final completer = Completer<ui.Image?>();
    final stream = AssetImage(path).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        final cropped = _cropFirstFrame(info.image);
        _ready[path] = cropped;
        _pending.remove(path);
        completer.complete(cropped);
      },
      onError: (Object error, StackTrace? stackTrace) {
        stream.removeListener(listener);
        _pending.remove(path);
        completer.complete(null);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  static ui.Image _cropFirstFrame(ui.Image sheet) {
    final edge = AppSpacing.islandFramePx.toDouble();
    final cell = ui.Rect.fromLTWH(0, 0, edge, edge);
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      sheet,
      cell,
      cell,
      ui.Paint()
        ..filterQuality = ui.FilterQuality.none
        ..isAntiAlias = false,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      AppSpacing.islandFramePx,
      AppSpacing.islandFramePx,
    );
    picture.dispose();
    return image;
  }
}
