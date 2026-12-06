import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/create/create_form_scaffold.dart';

/// Goal bundle form — `/create/bundle`. Body arrives in step 7-3.
class BundleCreateScreen extends StatelessWidget {
  const BundleCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CreateFormScaffold(title: l10n.createBundleTitle);
  }
}
