import 'package:flutter/material.dart';

import '../../models/goal_bundle.dart';
import 'goal_performance_gauge.dart';

/// How goal performance is drawn. Heatmap and graph modes are planned.
enum GoalPerformanceViewMode { gauge }

/// Active performance display mode.
const goalPerformanceViewMode = GoalPerformanceViewMode.gauge;

/// One goal item's result for the period being viewed.
class GoalPerformanceEntry {
  const GoalPerformanceEntry({
    required this.bundle,
    required this.item,
    required this.total,
    required this.target,
    required this.unit,
  });

  final GoalBundle bundle;
  final GoalItem item;

  /// Recorded amount over the viewed period.
  final int total;

  /// Gauge goal for the viewed period.
  final int target;

  /// Unit label shown after the target.
  final String unit;
}

/// Draws [entry] with the widget chosen by [goalPerformanceViewMode].
class GoalPerformanceView extends StatelessWidget {
  const GoalPerformanceView({super.key, required this.entry});

  final GoalPerformanceEntry entry;

  @override
  Widget build(BuildContext context) {
    switch (goalPerformanceViewMode) {
      case GoalPerformanceViewMode.gauge:
        return GoalPerformanceGauge(entry: entry);
    }
  }
}
