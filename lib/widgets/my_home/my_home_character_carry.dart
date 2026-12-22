part of 'my_home_character_controller.dart';

/// Dialogue keys and carry controls for the My Home character.
extension MyHomeCharacterCarry on MyHomeCharacterController {
  /// Localization keys for the six lines shown when the character is tapped.
  static const List<String> tapLineKeys = [
    'myHomeTapLine1',
    'myHomeTapLine2',
    'myHomeTapLine3',
    'myHomeTapLine4',
    'myHomeTapLine5',
    'myHomeTapLine6',
  ];

  /// Localization key for the line shown while the character is carried.
  static const String carryLineKey = 'myHomeCarryLine';

  /// Shows a random tap line that differs from the previous tap line.
  void tapCharacter() {
    if (_disposed || isCarried) return;
    isAutoMode = false;
    _pendingInteraction = null;
    _cancelAutoTimer();

    final choices = tapLineKeys
        .where((key) => key != _lastTapLine)
        .toList(growable: false);
    final line = choices[_random.nextInt(choices.length)];
    _lastTapLine = line;
    interactionBubble = line;
    _bubbleRemaining = AppDurations.myHomeTapBubble;
    if (!_paused) _startBubbleTimer();
    if (!_paused) _startIdleTimer();
    notifyChanged();
  }

  /// Lifts the character and stops movement and auto actions.
  void startCarry() {
    if (_disposed || isCarried) return;
    isCarried = true;
    isMoving = false;
    isAutoMode = false;
    _pendingInteraction = null;
    _moveTimer?.cancel();
    _moveTimer = null;
    _idleTimer?.cancel();
    _idleTimer = null;
    _cancelAutoTimer();
    _cancelBubbleTimer();
    targetU = u;
    targetV = v;
    interactionBubble = carryLineKey;
    notifyChanged();
  }

  /// Moves the carried character immediately to clamped floor coordinates.
  void updateCarry(double nextU, double nextV) {
    if (_disposed || !isCarried) return;
    final clampedU = MyHomeFurniture.clampCoord(nextU);
    final clampedV = MyHomeFurniture.clampCoord(nextV);
    if (clampedU < u) {
      facingLeft = true;
    } else if (clampedU > u) {
      facingLeft = false;
    }
    u = clampedU;
    v = clampedV;
    targetU = clampedU;
    targetV = clampedV;
    notifyChanged();
  }

  /// Puts the carried character down at its current clamped position.
  void endCarry() {
    if (_disposed || !isCarried) return;
    isCarried = false;
    u = MyHomeFurniture.clampCoord(u);
    v = MyHomeFurniture.clampCoord(v);
    targetU = u;
    targetV = v;
    isMoving = false;
    if (interactionBubble == carryLineKey) interactionBubble = null;
    if (!_paused) _startIdleTimer();
    notifyChanged();
  }
}
