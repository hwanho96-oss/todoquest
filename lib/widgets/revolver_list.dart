import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../state/task_item.dart';
import '../theme/app_spacing.dart';
import 'task_card.dart';

/// Collapsed-panel task list with revolver (wheel) transform on each card.
///
/// Keeps [ListView] + bouncing overscroll so pull-to-expand notifications
/// still reach [HomeTaskArea]. Snaps to card-top offsets after the finger
/// lifts. Does not use [ListWheelScrollView].
class RevolverList extends StatefulWidget {
  const RevolverList({
    super.key,
    required this.tasks,
    this.gapFactor = AppSpacing.cardGapCollapsedFactor,
  });

  final List<TaskItem> tasks;
  final double gapFactor;

  @override
  State<RevolverList> createState() => _RevolverListState();
}

class _RevolverListState extends State<RevolverList> {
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

  double _cardHeight(TaskItem task, double screenHeight) {
    return screenHeight *
        (task.isCompleted
            ? AppSpacing.cardCompletedHeightFactor
            : AppSpacing.cardHeightFactor);
  }

  double _itemStride(TaskItem task, double screenHeight, double gap) {
    return _cardHeight(task, screenHeight) + gap;
  }

  double _itemCenterY(int index, double screenHeight, double gap) {
    var top = 0.0;
    for (var i = 0; i < index; i++) {
      top += _itemStride(widget.tasks[i], screenHeight, gap);
    }
    return top + _cardHeight(widget.tasks[index], screenHeight) / 2;
  }

  /// Scroll offsets where each card's top edge aligns with the viewport top.
  List<double> _snapOffsets(double screenHeight, double gap) {
    final snaps = <double>[];
    var offset = 0.0;
    for (var i = 0; i < widget.tasks.length; i++) {
      snaps.add(offset);
      offset += _itemStride(widget.tasks[i], screenHeight, gap);
    }
    return snaps;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final gap = screenHeight * widget.gapFactor;
    final fallbackViewport =
        2 * (screenHeight * AppSpacing.cardHeightFactor) + gap;
    final snapOffsets = _snapOffsets(screenHeight, gap);

    return ListView.builder(
      controller: _controller,
      padding: EdgeInsets.zero,
      physics: AlwaysScrollableScrollPhysics(
        parent: RevolverSnapScrollPhysics(snapOffsets: snapOffsets),
      ),
      itemCount: widget.tasks.length,
      itemBuilder: (context, index) {
        final task = widget.tasks[index];
        final card = TaskCard(
          key: ValueKey<String>(task.id),
          task: task,
          gapFactor: widget.gapFactor,
        );

        return AnimatedBuilder(
          animation: _controller,
          child: card,
          builder: (context, child) {
            final offset =
                _controller.hasClients ? _controller.offset : 0.0;
            final viewportHeight = _controller.hasClients
                ? _controller.position.viewportDimension
                : fallbackViewport;
            final halfViewport = viewportHeight / 2;
            final centerY =
                _itemCenterY(index, screenHeight, gap) - offset;
            final d = halfViewport <= 0
                ? 0.0
                : (centerY - halfViewport) / halfViewport;
            final absD = d.abs();
            final rest = AppSpacing.revolverRestDistance;
            final denom = (1 - rest).clamp(0.0001, 1.0);
            final e = ((absD - rest) / denom).clamp(0.0, 1.0);

            if (e == 0) return child!;

            final scaleY = 1 - AppSpacing.revolverMaxScaleDrop * e;
            final scaleX = 1 -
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
              ..scale(scaleX, scaleY);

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

/// Bouncing physics that settles on card-top snap offsets after a fling.
class RevolverSnapScrollPhysics extends BouncingScrollPhysics {
  const RevolverSnapScrollPhysics({
    required this.snapOffsets,
    super.parent,
  });

  /// Cumulative card-top offsets (reuse of [_RevolverListState._itemStride]).
  final List<double> snapOffsets;

  @override
  RevolverSnapScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return RevolverSnapScrollPhysics(
      snapOffsets: snapOffsets,
      parent: buildParent(ancestor),
    );
  }

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
        mass: AppSpacing.revolverSnapSpringMass,
        stiffness: AppSpacing.revolverSnapSpringStiffness,
        ratio: AppSpacing.revolverSnapSpringDampingRatio,
      );

  double _nearestSnap(double value, double min, double max) {
    if (snapOffsets.isEmpty) {
      return value.clamp(min, max);
    }
    var best = snapOffsets.first.clamp(min, max);
    var bestDist = (best - value).abs();
    for (final snap in snapOffsets) {
      final clamped = snap.clamp(min, max);
      final dist = (clamped - value).abs();
      if (dist < bestDist) {
        best = clamped;
        bestDist = dist;
      }
    }
    return best;
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Preserve pull-to-expand / edge bounce while overscrolled.
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }

    final tolerance = toleranceFor(position);
    final test = super.createBallisticSimulation(position, velocity);
    final estimatedEnd = test?.x(double.infinity) ?? position.pixels;
    final target = _nearestSnap(
      estimatedEnd,
      position.minScrollExtent,
      position.maxScrollExtent,
    );

    if ((target - position.pixels).abs() < tolerance.distance) {
      return null;
    }

    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}
