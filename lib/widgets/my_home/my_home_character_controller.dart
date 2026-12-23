import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';

part 'my_home_character_carry.dart';

/// Moves the My Home character from floor taps and idle auto actions.
class MyHomeCharacterController extends ChangeNotifier {
  /// Notifies listeners from carry and dialogue helpers in this library.
  void notifyChanged() => notifyListeners();

  MyHomeCharacterController({
    List<MyHomeFurniture> Function()? placedFurniture,
    math.Random? random,
  }) : _placedFurniture = placedFurniture ?? (() => const []),
       _random = random ?? math.Random() {
    _startIdleTimer();
  }

  final List<MyHomeFurniture> Function() _placedFurniture;
  final math.Random _random;

  double u = AppSpacing.myHomeCharacterU;
  double v = AppSpacing.myHomeCharacterV;
  double targetU = AppSpacing.myHomeCharacterU;
  double targetV = AppSpacing.myHomeCharacterV;
  bool isMoving = false;
  bool facingLeft = false;
  bool isAutoMode = false;
  bool isCarried = false;
  String? interactionBubble;
  String? _lastTapLine;

  bool _disposed = false;
  bool _paused = false;
  String? _pendingInteraction;

  Timer? _idleTimer;
  Timer? _autoTimer;
  Timer? _bubbleTimer;
  Timer? _moveTimer;

  double _fromU = 0;
  double _fromV = 0;
  Duration _moveDuration = Duration.zero;
  Duration _moveHeld = Duration.zero;
  DateTime? _moveClockStart;
  Duration _bubbleRemaining = Duration.zero;
  Duration _autoRemaining = Duration.zero;

  /// Moves toward a floor point chosen by the user.
  void moveToUserTarget(double u, double v) {
    if (_disposed) return;
    isAutoMode = false;
    interactionBubble = null;
    _pendingInteraction = null;
    _cancelAutoTimer();
    _cancelBubbleTimer();
    _startMove(u, v);
    if (!_paused) _startIdleTimer();
    notifyListeners();
  }

  /// Enters auto mode immediately, unless the character is carried or the
  /// drawer is open.
  void enterAutoMode() {
    if (_disposed || _paused || isCarried || isAutoMode) return;
    _idleTimer?.cancel();
    _idleTimer = null;
    isAutoMode = true;
    notifyListeners();
    _scheduleAutoAction();
  }

  /// Stops movement and auto mode while the drawer is open. Closing it starts
  /// the idle timer again from the beginning.
  void setDrawerOpen(bool open) {
    if (_disposed || _paused == open) return;
    _paused = open;
    if (open) {
      _pauseTimers();
      _cancelAutoTimer();
      _cancelBubbleTimer();
      isAutoMode = false;
      isMoving = false;
      targetU = u;
      targetV = v;
      _pendingInteraction = null;
      interactionBubble = null;
      notifyListeners();
    } else {
      _startIdleTimer();
    }
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(AppDurations.myHomeIdleAutoDelay, () {
      if (_disposed || _paused) return;
      isAutoMode = true;
      notifyListeners();
      _scheduleAutoAction();
    });
  }

  void _scheduleAutoAction() {
    if (_disposed || _paused || !isAutoMode) return;
    _cancelAutoTimer();
    final span =
        AppDurations.myHomeAutoWaitMax.inMilliseconds -
        AppDurations.myHomeAutoWaitMin.inMilliseconds;
    _autoRemaining =
        AppDurations.myHomeAutoWaitMin +
        Duration(milliseconds: _random.nextInt(span + 1));
    _startAutoTimer();
  }

  void _startAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = Timer(_autoRemaining, () {
      _autoTimer = null;
      if (_disposed || _paused || !isAutoMode) return;
      _runAutoAction();
    });
  }

  void _runAutoAction() {
    final furniture = _placedFurniture();
    final interact = furniture.isNotEmpty && _random.nextBool();
    if (!interact) {
      _pendingInteraction = null;
      _startMove(_randomAutoCoord(), _randomAutoCoord());
      notifyListeners();
      return;
    }
    final item = furniture[_random.nextInt(furniture.length)];
    _pendingInteraction = item.id;
    _startMove(
      item.u,
      MyHomeFurniture.clampCoord(
        item.v + AppSpacing.myHomeFurnitureFrontOffset,
      ),
    );
    notifyListeners();
  }

  double _randomAutoCoord() {
    const min = AppSpacing.myHomeAutoCoordMin;
    const max = AppSpacing.myHomeAutoCoordMax;
    return min + _random.nextDouble() * (max - min);
  }

  void _startMove(double nextU, double nextV) {
    targetU = MyHomeFurniture.clampCoord(nextU);
    targetV = MyHomeFurniture.clampCoord(nextV);
    if (targetU < u) {
      facingLeft = true;
    } else if (targetU > u) {
      facingLeft = false;
    }
    _fromU = u;
    _fromV = v;
    final du = targetU - u;
    final dv = targetV - v;
    final distance = math.sqrt(du * du + dv * dv);
    final ratio = (distance / AppSpacing.myHomeMoveDistanceSpan).clamp(
      0.0,
      1.0,
    );
    final minMs = AppDurations.myHomeMoveMin.inMilliseconds;
    final maxMs = AppDurations.myHomeMoveMax.inMilliseconds;
    _moveDuration = Duration(
      milliseconds: (minMs + (maxMs - minMs) * ratio).round(),
    );
    _moveHeld = Duration.zero;
    _moveClockStart = null;
    _moveTimer?.cancel();
    if (distance == 0) {
      isMoving = false;
      _onArrived();
      return;
    }
    isMoving = true;
    if (!_paused) _startMoveTimer();
  }

  Duration get _moveElapsedNow {
    final start = _moveClockStart;
    return start == null
        ? _moveHeld
        : _moveHeld + clock.now().difference(start);
  }

  void _holdMoveClock() {
    if (_moveClockStart == null) return;
    _moveHeld += clock.now().difference(_moveClockStart!);
    _moveClockStart = null;
  }

  void _startMoveTimer() {
    _moveTimer?.cancel();
    _moveClockStart ??= clock.now();
    _moveTimer = Timer.periodic(AppDurations.myHomeMoveTick, (_) {
      if (_disposed || _paused) return;
      final total = _moveDuration.inMilliseconds;
      final t = total == 0
          ? 1.0
          : (_moveElapsedNow.inMilliseconds / total).clamp(0.0, 1.0);
      u = _fromU + (targetU - _fromU) * t;
      v = _fromV + (targetV - _fromV) * t;
      if (t >= 1) {
        _moveTimer?.cancel();
        _moveTimer = null;
        u = targetU;
        v = targetV;
        isMoving = false;
        _onArrived();
      }
      notifyListeners();
    });
  }

  void _onArrived() {
    final interaction = _pendingInteraction;
    _pendingInteraction = null;
    if (isAutoMode && interaction != null) {
      interactionBubble = bubbleFor(interaction);
      _bubbleRemaining = AppDurations.myHomeInteractionBubble;
      if (!_paused) _startBubbleTimer();
      return;
    }
    if (isAutoMode) _scheduleAutoAction();
  }

  void _startBubbleTimer() {
    _bubbleTimer?.cancel();
    _bubbleTimer = Timer(_bubbleRemaining, () {
      _bubbleTimer = null;
      if (_disposed) return;
      interactionBubble = null;
      notifyListeners();
      _scheduleAutoAction();
    });
  }

  /// Korean interaction line for a furniture [id].
  static String? bubbleFor(String id) {
    switch (id) {
      case MyHomeFurniture.chairId:
        return '잠깐 쉬자~ 🪑';
      case MyHomeFurniture.sofaId:
        return '푹신하다~ 💤';
      case MyHomeFurniture.tvId:
        return '재밌다! 📺';
      case MyHomeFurniture.plantId:
        return '쑥쑥 자라라 🌱';
      default:
        return null;
    }
  }

  void _pauseTimers() {
    _holdMoveClock();
    _idleTimer?.cancel();
    _idleTimer = null;
    _moveTimer?.cancel();
    _moveTimer = null;
    _autoTimer?.cancel();
    _autoTimer = null;
    _bubbleTimer?.cancel();
    _bubbleTimer = null;
  }

  void _cancelAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  void _cancelBubbleTimer() {
    _bubbleTimer?.cancel();
    _bubbleTimer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _idleTimer?.cancel();
    _autoTimer?.cancel();
    _bubbleTimer?.cancel();
    _moveTimer?.cancel();
    super.dispose();
  }
}
