import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import 'bundle_revolver_list.dart';
import 'task_page_notice.dart';

/// "Analysis" page: goal items from every bundle, one card at a time.
class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final entries = [
      for (final bundle in state.bundles)
        for (final item in bundle.items)
          BundleGoalEntry(bundle: bundle, item: item),
    ];

    if (state.bundles.isEmpty || entries.isEmpty) {
      return TaskPageNotice(title: l10n.statsNoBundles);
    }
    return BundleRevolverList(entries: entries);
  }
}
