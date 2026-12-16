import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// 3-second long press that opens island selection mode.
Map<Type, GestureRecognizerFactory> islandLongPressGestures(
  VoidCallback onLongPress,
) {
  return <Type, GestureRecognizerFactory>{
    LongPressGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(
            duration: AppDurations.islandSelectHoldDuration,
          ),
          (instance) => instance.onLongPress = onLongPress,
        ),
  };
}

/// Floating "Done" button of island selection mode, slides up from below.
class IslandSelectDoneButton extends StatelessWidget {
  const IslandSelectDoneButton({
    super.key,
    required this.visible,
    required this.onPressed,
  });

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Injected by MainShell: floating tab bar + bottom gap (+ device safe).
    final tabOccupied = MediaQuery.paddingOf(context).bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: tabOccupied + AppSpacing.islandSelectDoneBottomGap,
          child: IgnorePointer(
            ignoring: !visible,
            child: AnimatedSlide(
              offset: visible ? Offset.zero : const Offset(0, 1.4),
              duration: visible
                  ? AppDurations.islandDoneBounceDuration
                  : AppDurations.islandDoneHideDuration,
              curve: visible
                  ? AppDurations.islandDoneBounceCurve
                  : Curves.easeIn,
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: visible
                    ? AppDurations.islandDoneBounceDuration
                    : AppDurations.islandDoneHideDuration,
                child: Center(
                  child: Material(
                    color: AppColors.toastBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    child: InkWell(
                      onTap: visible ? onPressed : null,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusCard,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.islandSelectDonePaddingH,
                          vertical: AppSpacing.islandSelectDonePaddingV,
                        ),
                        child: Text(
                          l10n.islandSelectDone,
                          style: AppTextStyles.chapterTitle.copyWith(
                            color: AppColors.goldHi,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Left / right arrows of island selection mode, pinned to the stage edges.
class IslandChevronRow extends StatelessWidget {
  const IslandChevronRow({
    super.key,
    required this.size,
    required this.canGoBack,
    required this.canGoForward,
    required this.onBack,
    required this.onForward,
  });

  final double size;
  final bool canGoBack;
  final bool canGoForward;
  final VoidCallback onBack;
  final VoidCallback onForward;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IslandChevron(
          icon: Icons.chevron_left,
          size: size,
          enabled: canGoBack,
          onTap: onBack,
        ),
        const Spacer(),
        _IslandChevron(
          icon: Icons.chevron_right,
          size: size,
          enabled: canGoForward,
          onTap: onForward,
        ),
      ],
    );
  }
}

class _IslandChevron extends StatelessWidget {
  const _IslandChevron({
    required this.icon,
    required this.size,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : AppSpacing.islandChevronDisabledOpacity,
      child: IconButton(
        onPressed: enabled ? onTap : null,
        iconSize: size,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(width: size, height: size),
        icon: Icon(icon, color: AppColors.white),
      ),
    );
  }
}
