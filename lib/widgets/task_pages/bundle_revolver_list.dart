import 'package:flutter/material.dart';

import '../../models/goal_bundle.dart';
import '../../theme/app_spacing.dart';
import '../revolver_list.dart';
import 'home_goal_card.dart';

/// One goal item together with the bundle it belongs to.
class BundleGoalEntry {
  const BundleGoalEntry({required this.bundle, required this.item});

  final GoalBundle bundle;
  final GoalItem item;
}

/// Collapsed analysis list of goal items, one card per viewport.
///
/// Reuses [RevolverSnapScrollPhysics] and the revolver transform constants.
/// [ListView] keeps bouncing overscroll so pull-to-expand still works.
class BundleRevolverList extends StatefulWidget {
  const BundleRevolverList({super.key, required this.entries});

  final List<BundleGoalEntry> entries;

  @override
  State<BundleRevolverList> createState() => _BundleRevolverListState();
}

class _BundleRevolverListState extends State<BundleRevolverList> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _stride(double screenHeight) {
    return AppSpacing.collapsedTaskListHeight(screenHeight);
  }

  double _cardHeight(double screenHeight) {
    return _stride(screenHeight) -
        screenHeight * AppSpacing.cardGapCollapsedFactor;
  }

  double _itemCenterY(int index, double screenHeight) {
    return index * _stride(screenHeight) + _cardHeight(screenHeight) / 2;
  }

  List<double> _snapOffsets(double screenHeight) {
    return [
      for (var i = 0; i < widget.entries.length; i++) i * _stride(screenHeight),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final fallbackViewport = AppSpacing.collapsedTaskListHeight(screenHeight);
    final snapOffsets = _snapOffsets(screenHeight);

    return ListView.builder(
      controller: _controller,
      padding: EdgeInsets.zero,
      physics: AlwaysScrollableScrollPhysics(
        parent: RevolverSnapScrollPhysics(snapOffsets: snapOffsets),
      ),
      itemCount: widget.entries.length,
      itemBuilder: (context, index) {
        final entry = widget.entries[index];
        final card = HomeGoalCard(
          key: ValueKey<String>(entry.item.id),
          bundle: entry.bundle,
          item: entry.item,
        );

        return AnimatedBuilder(
          animation: _controller,
          child: card,
          builder: (context, child) {
            final offset = _controller.hasClients ? _controller.offset : 0.0;
            final viewportHeight = _controller.hasClients
                ? _controller.position.viewportDimension
                : fallbackViewport;
            final halfViewport = viewportHeight / 2;
            final centerY = _itemCenterY(index, screenHeight) - offset;
            final d = halfViewport <= 0
                ? 0.0
                : (centerY - halfViewport) / halfViewport;
            final absD = d.abs();
            final rest = AppSpacing.revolverRestDistance;
            final denom = (1 - rest).clamp(0.0001, 1.0);
            final e = ((absD - rest) / denom).clamp(0.0, 1.0);

            if (e == 0) return child!;

            final scaleY = 1 - AppSpacing.revolverMaxScaleDrop * e;
            final scaleX =
                1 -
                AppSpacing.revolverMaxScaleDrop *
                    AppSpacing.revolverHorizontalScaleFactor *
                    e;
            final sign = d == 0 ? 0.0 : d.sign;
            final rotateX = -sign * AppSpacing.revolverMaxTilt * e;
            final opacity = 1 - AppSpacing.revolverMaxFade * e;
            final alignment = d < 0
                ? Alignment.bottomCenter
                : Alignment.topCenter;

            final matrix = Matrix4.identity()
              ..setEntry(3, 2, AppSpacing.revolverPerspective)
              ..rotateX(rotateX)
              ..scaleByDouble(scaleX, scaleY, scaleX, 1.0);

            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform(
                alignment: alignment,
                transform: matrix,
                transformHitTests: true,
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
