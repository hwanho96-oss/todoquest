import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Page indicators + current page name under the collapsed task cards.
///
/// Space is always reserved. Opacity stays 0 until [onSwipeActivity] runs,
/// then fades out [AppSpacing.pageDotsHideDelay] after the last activity.
class PageDots extends StatefulWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.label,
    required this.activityTick,
  });

  final int count;
  final int index;
  final String label;

  /// Bumped by the parent on horizontal swipe activity to reveal / reset hide.
  final int activityTick;

  @override
  State<PageDots> createState() => _PageDotsState();
}

class _PageDotsState extends State<PageDots> {
  double _opacity = 0;
  Timer? _hideTimer;

  @override
  void didUpdateWidget(PageDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activityTick != oldWidget.activityTick) {
      _reveal();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _reveal() {
    _hideTimer?.cancel();
    if (_opacity != 1) {
      setState(() => _opacity = 1);
    }
    _hideTimer = Timer(AppSpacing.pageDotsHideDelay, () {
      if (!mounted) return;
      setState(() => _opacity = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: _opacity == 0,
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: AppSpacing.pageDotsFadeDuration,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.count; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.pageDotGap),
                  _Dot(active: i == widget.index),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionLabel.copyWith(
                color: AppColors.section,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    const size = AppSpacing.pageDotSize;
    if (active) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white25,
        border: Border.all(
          color: AppColors.white90,
          width: AppSpacing.pageDotStrokeWidth,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
    );
  }
}
