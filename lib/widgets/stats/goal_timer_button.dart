import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Start / stop pill for a time goal. While running shows `mm:ss` + stop.
///
/// The start time lives in [AppState]; this widget only repaints the label.
class GoalTimerButton extends StatefulWidget {
  const GoalTimerButton({super.key, required this.item, required this.enabled});

  final GoalItem item;

  /// False when the selected day is not today.
  final bool enabled;

  @override
  State<GoalTimerButton> createState() => _GoalTimerButtonState();
}

class _GoalTimerButtonState extends State<GoalTimerButton> {
  Timer? _ticker;

  void _syncTicker(bool running) {
    if (running && _ticker == null) {
      _ticker = Timer.periodic(AppDurations.goalTimerTick, (_) {
        if (mounted) setState(() {});
      });
    } else if (!running && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  static String _format(Duration elapsed) {
    final seconds = elapsed.isNegative ? 0 : elapsed.inSeconds;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(seconds ~/ 60)}:${two(seconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final palette = appState.palette;
    final startedAt = appState.goalTimerStartedAt(widget.item.id);
    final running = startedAt != null;
    _syncTicker(running);

    final label = running
        ? '${_format(appState.dayClock.now().difference(startedAt))} '
              '${l10n.statsTimerStop}'
        : l10n.statsTimerStart;
    final VoidCallback? onPressed = !widget.enabled
        ? null
        : running
        ? () => context.read<AppState>().stopGoalTimer(widget.item)
        : () => context.read<AppState>().startGoalTimer(widget.item.id);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: SizedBox(
        height: AppSpacing.statsTimerButtonHeight,
        child: Material(
          color: running ? palette.accent : palette.inputBg,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.statsTimerButtonPaddingH,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.calendarPill.copyWith(
                    color: onPressed == null
                        ? palette.textSecondary
                        : running
                        ? palette.accentText
                        : palette.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
