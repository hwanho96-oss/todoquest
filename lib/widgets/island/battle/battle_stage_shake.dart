import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../../theme/app_durations.dart';
import '../../../theme/app_spacing.dart';

/// Shakes its child by whole pixels whenever a battle hit lands.
class BattleStageShake extends StatefulWidget {
  const BattleStageShake({
    super.key,
    required this.enabled,
    required this.scale,
    required this.child,
  });

  /// Only the beach stage shakes.
  final bool enabled;
  final int scale;
  final Widget child;

  @override
  State<BattleStageShake> createState() => _BattleStageShakeState();
}

class _BattleStageShakeState extends State<BattleStageShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake;
  int _seenHit = 0;
  bool _bound = false;

  /// Integer source-pixel offsets, played in order across the shake.
  static const List<Offset> _steps = [
    Offset(1, 0),
    Offset(-1, 1),
    Offset(1, -1),
    Offset(-1, 0),
    Offset.zero,
  ];

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: AppDurations.battleStageShake,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bound) return;
    _bound = true;
    _seenHit = context.read<AppState>().battleHitSerial;
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hit = context.watch<AppState>().battleHitSerial;
    if (hit != _seenHit) {
      _seenHit = hit;
      if (widget.enabled) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _shake.forward(from: 0);
        });
      }
    }
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        var offset = Offset.zero;
        if (_shake.isAnimating && widget.enabled) {
          final index = (_shake.value * _steps.length).floor().clamp(
            0,
            _steps.length - 1,
          );
          offset =
              _steps[index] *
              (AppSpacing.battleStageShakeDistance * widget.scale).toDouble();
        }
        return Transform.translate(offset: offset, child: child);
      },
      child: widget.child,
    );
  }
}
