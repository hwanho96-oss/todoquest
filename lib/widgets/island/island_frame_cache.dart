import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Whole island sheets (every cell 200×200), kept for the app's run.
///
/// Images live in this cache for good, so island pages that are rebuilt
/// (selection mode, page swipes) can draw on their first frame.
abstract final class IslandFrameCache {
  static final Map<String, ui.Image> _ready = {};
  static final Map<String, Future<ui.Image?>> _pending = {};

  /// The sheet if it has already been loaded.
  static ui.Image? peek(String path) => _ready[path];

  /// Loads a sheet. Null when the asset is missing or broken.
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
        // Own handle: the framework image cache may evict its copy.
        final image = info.image.clone();
        _ready[path] = image;
        _pending.remove(path);
        completer.complete(image);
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
}
