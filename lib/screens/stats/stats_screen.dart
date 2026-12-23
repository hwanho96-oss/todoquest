import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../../widgets/calendar/app_calendar.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/stats/goal_performance_results.dart';
import '../../widgets/stats/performance_period_buttons.dart';

/// Stats tab: calendar to pick a day, weekly or monthly performance of all
/// goal bundles.
///
/// Selected performance period / day / month are session-only and survive tab
/// switches.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with AutomaticKeepAliveClientMixin {
  GoalPeriod? _period;
  late DateTime _selectedDay;
  late DateTime _focusedMonth;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final today = context.read<AppState>().dayClock.today();
    _selectedDay = today;
    _focusedMonth = today;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final palette = appState.palette;
    final today = appState.dayClock.today();
    final bundles = appState.bundles;
    final period = _period;
    const range = AppRules.statsMonthRange;
    final side =
        MediaQuery.sizeOf(context).width * AppSpacing.calendarSideFactor;

    final String? message;
    if (bundles.isEmpty) {
      message = l10n.statsNoBundles;
    } else if (period == null) {
      message = l10n.statsPickPerformanceHint;
    } else {
      message = null;
    }

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: -MediaQuery.paddingOf(context).bottom,
          child: SafeAssetImage(
            assetPath: ArtAssets.background(palette.id),
            label: palette.id,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  AppSpacing.statsTopGap,
                  side,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCalendar(
                      focusedMonth: _focusedMonth,
                      onFocusedMonthChanged: (month) =>
                          setState(() => _focusedMonth = month),
                      selectedDate: _selectedDay,
                      onDateSelected: (day) =>
                          setState(() => _selectedDay = day),
                      firstDate: DateTime(today.year, today.month - range),
                      lastDate: DateTime(
                        today.year,
                        today.month + range + 1,
                        0,
                      ),
                      hint: l10n.statsPickPerformanceHint,
                    ),
                    const SizedBox(height: AppSpacing.statsSectionGap),
                    PerformancePeriodButtons(
                      selected: period,
                      onSelected: (value) => setState(() => _period = value),
                    ),
                    const SizedBox(height: AppSpacing.statsSectionGap),
                    Text(
                      l10n.statsResultsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.formLabel.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: message != null
                    ? Padding(
                        padding: EdgeInsets.fromLTRB(
                          side,
                          AppSpacing.formLabelGap,
                          side,
                          0,
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.formInput.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          side,
                          0,
                          side,
                          // MainShell already insets this tab by tabOccupied
                          // (tab height + gap + safe bottom).
                          AppSpacing.md,
                        ),
                        child: GoalPerformanceResults(
                          period: period!,
                          day: _selectedDay,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
