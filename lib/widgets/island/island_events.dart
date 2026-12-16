import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../theme/app_durations.dart';
import '../../theme/art_assets.dart';

/// Random one-shot events of one island (coconuts, woodpecker, penguin).
///
/// Holds only the frame each event layer should show; looping layers are not
/// its business. Everything runs on [Timer]s, so the owner must call [stop]
/// when the island is off screen (Timers ignore TickerMode) and [dispose].
class IslandEvents {
  IslandEvents({
    required String islandId,
    required this.onChanged,
    Random? random,
  }) : islandId = ArtAssets.normalizeIslandId(islandId),
       _random = random ?? Random() {
    _resetFrames();
  }

  final String islandId;

  /// Called after a frame value changed.
  final VoidCallback onChanged;
  final Random _random;

  final Map<String, int> _frames = {};
  final Set<Timer> _timers = {};
  int? _penguinFrame;
  bool _running = false;
  bool _pecking = false;
  bool _blinking = false;

  static const List<String> _coconuts = [
    ArtAssets.beachCoconutL1Path,
    ArtAssets.beachCoconutL2Path,
    ArtAssets.beachCoconutR1Path,
    ArtAssets.beachCoconutR2Path,
  ];

  /// Frame of an event-driven layer (0 at rest); null for looping layers.
  int? frameOf(String path) => _frames[path];

  /// Penguin frame while it plays; null means do not draw the penguin.
  int? get penguinFrame => _penguinFrame;

  void _resetFrames() {
    _frames.clear();
    switch (islandId) {
      case 'beach':
        for (final path in _coconuts) {
          _frames[path] = 0;
        }
      case 'green':
        _frames[ArtAssets.greenWoodpeckerPath] = 0;
    }
    _penguinFrame = null;
    _pecking = false;
    _blinking = false;
  }

  /// Starts scheduling (idempotent).
  void start() {
    if (_running) return;
    _running = true;
    switch (islandId) {
      case 'beach':
        _scheduleCoconuts();
      case 'green':
        _schedulePeck();
        _scheduleBlinkCheck();
      case 'snow':
        _schedulePenguin();
    }
  }

  /// Cancels every timer and returns all layers to rest.
  void stop() {
    _cancelAll();
    _running = false;
    final changed = _penguinFrame != null || _frames.values.any((f) => f != 0);
    _resetFrames();
    if (changed) onChanged();
  }

  /// Cancels timers without notifying (the owner is going away).
  void dispose() {
    _cancelAll();
    _running = false;
  }

  void _cancelAll() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _after(Duration delay, VoidCallback action) {
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      action();
    });
    _timers.add(timer);
  }

  Duration _between(Duration min, Duration max) {
    final span = max.inMilliseconds - min.inMilliseconds;
    return Duration(milliseconds: min.inMilliseconds + _random.nextInt(span));
  }

  /// Shows each of [frames] for one frame duration, then calls [done].
  void _play(
    List<int> frames,
    void Function(int frame) show,
    VoidCallback done, {
    Duration delay = Duration.zero,
  }) {
    var index = 0;
    void step() {
      show(frames[index]);
      onChanged();
      index++;
      _after(
        AppDurations.islandFrameDuration,
        index < frames.length ? step : done,
      );
    }

    if (delay == Duration.zero) {
      step();
    } else {
      _after(delay, step);
    }
  }

  // Beach: one or two coconuts fall now and then.
  void _scheduleCoconuts() {
    _after(
      _between(
        AppDurations.islandRareEventMinInterval,
        AppDurations.islandRareEventMaxInterval,
      ),
      _dropCoconuts,
    );
  }

  void _dropCoconuts() {
    final picked = List.of(_coconuts)..shuffle(_random);
    final count = _random.nextDouble() < AppDurations.islandCoconutSingleChance
        ? 1
        : 2;
    final fall = [
      for (
        var f = AppDurations.islandCoconutFirstFrame;
        f <= AppDurations.islandCoconutLastFrame;
        f++
      )
        f,
    ];
    var remaining = count;
    for (var i = 0; i < count; i++) {
      final path = picked[i];
      final extra = i == 0
          ? 0
          : _random.nextInt(AppDurations.islandCoconutMaxExtraDelayFrames + 1);
      _play(fall, (frame) => _frames[path] = frame, () {
        _frames[path] = 0;
        onChanged();
        if (--remaining == 0) _scheduleCoconuts();
      }, delay: AppDurations.islandFrameDuration * extra);
    }
  }

  // Green: woodpecker pecks, and blinks while resting.
  void _schedulePeck() {
    _after(
      _between(
        AppDurations.islandPeckMinInterval,
        AppDurations.islandPeckMaxInterval,
      ),
      _peck,
    );
  }

  void _peck() {
    const path = ArtAssets.greenWoodpeckerPath;
    final sequence = _random.nextDouble() < AppDurations.islandPeck3Chance
        ? AppDurations.islandPeck3Sequence
        : AppDurations.islandPeck2Sequence;
    _pecking = true;
    _play(sequence, (frame) => _frames[path] = frame, () {
      _frames[path] = 0;
      _pecking = false;
      onChanged();
      _schedulePeck();
    });
  }

  void _scheduleBlinkCheck() {
    _after(AppDurations.islandBlinkCheckInterval, _blinkCheck);
  }

  void _blinkCheck() {
    const path = ArtAssets.greenWoodpeckerPath;
    final blink =
        !_pecking &&
        !_blinking &&
        _random.nextDouble() < AppDurations.islandBlinkChance;
    if (!blink) {
      _scheduleBlinkCheck();
      return;
    }
    _blinking = true;
    _frames[path] = AppDurations.islandBlinkFrame;
    onChanged();
    _after(AppDurations.islandFrameDuration, () {
      // A peck may have started meanwhile and owns the frame then.
      if (!_pecking) _frames[path] = 0;
      _blinking = false;
      onChanged();
      _scheduleBlinkCheck();
    });
  }

  // Snow: the penguin peeks out of the lake now and then.
  void _schedulePenguin() {
    _after(
      _between(
        AppDurations.islandRareEventMinInterval,
        AppDurations.islandRareEventMaxInterval,
      ),
      _peekPenguin,
    );
  }

  void _peekPenguin() {
    final frames = [
      for (var f = 0; f <= AppDurations.islandPenguinLastFrame; f++) f,
    ];
    _play(frames, (frame) => _penguinFrame = frame, () {
      _penguinFrame = null;
      onChanged();
      _schedulePenguin();
    });
  }
}
