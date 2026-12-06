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
import '../../widgets/stats/bundle_picker.dart';
import '../../widgets/stats/goal_result_card.dart';
import '../../widgets/wood_plus_layout.dart';

/// Stats tab: calendar to pick a day, results of the chosen goal bundle.
///
/// Selected bundle / day / month are session-only and survive tab switches.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with AutomaticKeepAliveClientMixin {
  String? _bundleId;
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

  Future<void> _pickBundle(List<GoalBundle> bundles) async {
    if (bundles.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).statsNoBundles)),
        );
      return;
    }
    final picked = await showBundlePickerSheet(
      context: context,
      bundles: bundles,
      selectedId: _bundleId,
    );
    if (picked == null || !mounted) return;
    setState(() => _bundleId = picked.id == _bundleId ? null : picked.id);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final palette = appState.palette;
    final today = appState.dayClock.today();
    final bundles = appState.bundles;
    final bundle = bundles.where((b) => b.id == _bundleId).firstOrNull;
    const range = AppRules.statsMonthRange;

    final String message;
    if (bundles.isEmpty) {
      message = l10n.statsNoBundles;
    } else if (bundle == null) {
      message = l10n.statsPickBundleBody;
    } else {
      message = bundle.name;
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
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width * AppSpacing.calendarSideFactor,
              AppSpacing.statsTopGap,
              MediaQuery.sizeOf(context).width * AppSpacing.calendarSideFactor,
              AppSpacing.md +
                  woodPlusClearance(
                    screen: MediaQuery.sizeOf(context),
                    topInset: MediaQuery.paddingOf(context).top,
                    tabOccupied: MediaQuery.paddingOf(context).bottom,
                  ),
            ),
            children: [
              AppCalendar(
                focusedMonth: _focusedMonth,
                onFocusedMonthChanged: (month) =>
                    setState(() => _focusedMonth = month),
                selectedDate: _selectedDay,
                onDateSelected: (day) => setState(() => _selectedDay = day),
                firstDate: DateTime(today.year, today.month - range),
                lastDate: DateTime(today.year, today.month + range + 1, 0),
                headerTrailing: BundleSelectPill(
                  onPressed: () => _pickBundle(bundles),
                ),
                hint: bundle?.name ?? l10n.statsPickBundleHint,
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
              const SizedBox(height: AppSpacing.formLabelGap),
              Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.formInput.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              if (bundle != null)
                for (final item in bundle.items) ...[
                  const SizedBox(height: AppSpacing.statsSectionGap),
                  GoalResultCard(
                    key: ValueKey(item.id),
                    item: item,
                    kind: bundle.kind,
                    day: _selectedDay,
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}
