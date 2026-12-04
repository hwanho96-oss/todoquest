import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Simple gold-on-track progress bar used by analysis / expanded bodies.
class TaskProgressBar extends StatelessWidget {
  const TaskProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusHandle),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: AppSpacing.progressBarHeight,
        backgroundColor: AppColors.track,
        color: AppColors.gold,
      ),
    );
  }
}
