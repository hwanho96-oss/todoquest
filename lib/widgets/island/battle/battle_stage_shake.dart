import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../../theme/app_durations.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/art_assets.dart';

/// Shakes its child by whole pixels whenever a battle hit lands on this island.
class BattleStageShake extends StatefulWidget {
  const BattleStageShake({
    super.key,
    required this.islandId,
    required this.scale,
    required this.child,
  });

  final String islandId;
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

  String get _island => ArtAssets.normalizeIslandId(widget.islandId);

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
    _seenHit = context.read<AppState>().islandHitSerial(_island);
  }

  @override
  void didUpdateWidget(BattleStageShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (ArtAssets.normalizeIslandId(oldWidget.islandId) != _island) {
      _seenHit = context.read<AppState>().islandHitSerial(_island);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hit = context.watch<AppState>().islandHitSerial(_island);
    if (hit != _seenHit) {
      _seenHit = hit;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _shake.forward(from: 0);
      });
    }
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        var offset = Offset.zero;
        if (_shake.isAnimating) {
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
