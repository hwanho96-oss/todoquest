import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../analytics/analytics_events.dart';
import '../../analytics/analytics_service.dart';
import '../../core/app_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../models/task_tag.dart';
import '../../state/app_state.dart';
import '../../theme/app_durations.dart';
import '../../widgets/create/accent_segmented.dart';
import '../../widgets/create/create_form_scaffold.dart';
import '../../widgets/create/form_outline_button.dart';
import '../../widgets/create/form_primary_button.dart';
import '../../widgets/create/form_section.dart';
import '../../widgets/create/form_text_field.dart';
import '../../widgets/create/goal_item_card.dart';
import '../../widgets/create/tag_select_field.dart';

/// Goal bundle form — `/create/bundle`. Saves to [AppState.bundles].
class BundleCreateScreen extends StatefulWidget {
  const BundleCreateScreen({super.key});

  @override
  State<BundleCreateScreen> createState() => _BundleCreateScreenState();
}

class _BundleCreateScreenState extends State<BundleCreateScreen> {
  final _nameController = TextEditingController();
  final List<GoalItemFields> _items = [];
  GoalKind _kind = GoalKind.amount;
  TaskTag? _tag;

  /// Distinguishes items added on this screen; save time makes ids global.
  int _nextItemId = 0;

  /// Timestamp fixed for this screen so item ids stay unique across bundles.
  final int _itemIdStamp = DateTime.now().microsecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    _items.add(_newItem());
    context.read<AnalyticsService>().logScreenView(
      AnalyticsValues.screenCreateBundle,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  GoalItemFields _newItem() =>
      GoalItemFields('item_${_itemIdStamp}_${_nextItemId++}');

  bool get _canAddItem => _items.length < AppRules.maxBundleItems;

  void _addItem() {
    if (!_canAddItem) return;
    final item = _newItem();
    setState(() => _items.add(item));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = item.scrollKey.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: AppDurations.formScrollToItemDuration,
        curve: AppDurations.formScrollToItemCurve,
      );
    });
  }

  void _removeItem(GoalItemFields item) {
    if (_items.length <= 1) return;
    setState(() => _items.remove(item));
    // Fields still hold the controllers until the next frame rebuilds them.
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  GoalBundle _buildBundle() {
    final now = DateTime.now();
    return GoalBundle(
      id: 'bundle_${now.microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      kind: _kind,
      tagId: _tag?.id,
      items: List.unmodifiable(_items.map((item) => item.toItem(_kind))),
      createdAt: now,
    );
  }

  void _submit() {
    final bundle = _buildBundle();
    if (!bundle.isValid) return;
    final state = context.read<AppState>();
    if (state.hasReachedFreeBundleLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).freeBundleLimitNotice),
        ),
      );
      return;
    }
    state.addBundle(bundle);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canRemove = _items.length > 1;

    return CreateFormScaffold(
      title: l10n.createBundleTitle,
      bottom: ListenableBuilder(
        listenable: Listenable.merge([
          _nameController,
          for (final item in _items) ...item.listenables,
        ]),
        builder: (context, _) => FormPrimaryButton(
          label: l10n.bundleSubmit,
          onPressed: _buildBundle().isValid ? _submit : null,
        ),
      ),
      children: [
        FormSection(
          label: l10n.bundleNameLabel,
          child: FormTextField(
            controller: _nameController,
            hintText: l10n.bundleNameHint,
            textInputAction: TextInputAction.next,
          ),
        ),
        FormSection(
          label: l10n.bundleKindLabel,
          child: AccentSegmented<GoalKind>(
            options: GoalKind.values,
            selected: _kind,
            labelOf: (kind) => kind == GoalKind.amount
                ? l10n.bundleKindAmount
                : l10n.bundleKindTime,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
        ),
        FormSection(
          label: l10n.formTagLabel,
          child: TagSelectField(
            selected: _tag,
            onChanged: (tag) => setState(() => _tag = tag),
          ),
        ),
        for (final (i, item) in _items.indexed)
          GoalItemCard(
            key: item.scrollKey,
            number: i + 1,
            fields: item,
            kind: _kind,
            onPeriodChanged: (period) => setState(() => item.period = period),
            onRemove: canRemove ? () => _removeItem(item) : null,
          ),
        if (_canAddItem)
          FormOutlineButton(
            icon: Icons.add,
            label: l10n.bundleAddItem,
            onPressed: _addItem,
          ),
      ],
    );
  }
}
