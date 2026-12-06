import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Page indicators + current page name under the collapsed task cards.
///
/// Space is always reserved. Opacity stays 0 until swipe activity, then the
/// label fades after [AppDurations.pageLabelHideDelay] and the dots after
/// [AppDurations.pageDotsHideDelay] once swiping ends.
class PageDots extends StatefulWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.label,
    required this.activityTick,
    required this.isSwiping,
  });

  final int count;
  final int index;
  final String label;

  /// Bumped by the parent on horizontal swipe activity to reveal / reset hide.
  final int activityTick;

  /// True while a horizontal page swipe is in progress (ScrollStart…ScrollEnd).
  final bool isSwiping;

  @override
  State<PageDots> createState() => _PageDotsState();
}

class _PageDotsState extends State<PageDots> {
  double _dotsOpacity = 0;
  double _labelOpacity = 0;
  Timer? _dotsHideTimer;
  Timer? _labelHideTimer;

  @override
  void didUpdateWidget(PageDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activityTick != oldWidget.activityTick ||
        widget.isSwiping != oldWidget.isSwiping) {
      _onActivity();
    }
  }

  @override
  void dispose() {
    _dotsHideTimer?.cancel();
    _labelHideTimer?.cancel();
    super.dispose();
  }

  void _onActivity() {
    _dotsHideTimer?.cancel();
    _labelHideTimer?.cancel();
    if (_dotsOpacity != 1 || _labelOpacity != 1) {
      setState(() {
        _dotsOpacity = 1;
        _labelOpacity = 1;
      });
    }
    if (widget.isSwiping) return;

    _labelHideTimer = Timer(AppDurations.pageLabelHideDelay, () {
      if (!mounted) return;
      setState(() => _labelOpacity = 0);
    });
    _dotsHideTimer = Timer(AppDurations.pageDotsHideDelay, () {
      if (!mounted) return;
      setState(() => _dotsOpacity = 0);
    });
  }

  Duration _durationFor(double opacity) => opacity == 1
      ? AppDurations.pageDotsAppearDuration
      : AppDurations.pageDotsFadeDuration;

  Duration _labelDurationFor(double opacity) => opacity == 1
      ? AppDurations.pageDotsAppearDuration
      : AppDurations.pageLabelFadeDuration;

  @override
  Widget build(BuildContext context) {
    final ignoring = _dotsOpacity == 0 && _labelOpacity == 0;

    return IgnorePointer(
      ignoring: ignoring,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.pageDotsTopGap),
          AnimatedOpacity(
            opacity: _dotsOpacity,
            duration: _durationFor(_dotsOpacity),
            curve: _dotsOpacity == 0
                ? AppDurations.pageDotsOnlyFadeCurve
                : AppDurations.pageDotsFadeCurve,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.count; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.pageDotGap),
                  _Dot(active: i == widget.index),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AnimatedOpacity(
            opacity: _labelOpacity,
            duration: _labelDurationFor(_labelOpacity),
            curve: AppDurations.pageDotsFadeCurve,
            child: SizedBox(
              height: AppSpacing.pageLabelHeight,
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: AppTextStyles.sectionLabel.copyWith(
                  color: AppColors.section,
                ),
              ),
            ),
          ),
        ],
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
