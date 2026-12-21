import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../analytics/analytics_events.dart';
import '../../analytics/analytics_service.dart';
import '../../core/app_rules.dart';
import '../../core/route_origin.dart';
import '../../l10n/app_localizations.dart';
import '../../models/task_draft.dart';
import '../../models/task_repeat.dart';
import '../../models/task_tag.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/calendar/app_date_picker.dart';
import '../../widgets/create/checklist_editor.dart';
import '../../widgets/create/create_form_scaffold.dart';
import '../../widgets/create/form_primary_button.dart';
import '../../widgets/create/form_section.dart';
import '../../widgets/create/form_text_field.dart';
import '../../widgets/create/form_value_row.dart';
import '../../widgets/create/light_cap_notice.dart';
import '../../widgets/create/repeat_select_field.dart';
import '../../widgets/create/tag_select_field.dart';

/// Create-task form — pushed above the tab shell via `/create`.
class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _titleController = TextEditingController();
  final _checklistController = TextEditingController();
  final List<String> _checklist = [];
  late DateTime _date;
  TimeOfDay? _time;
  TaskRepeatKind _repeatKind = TaskRepeatKind.none;
  List<int> _weekDays = const [];
  TaskTag? _tag;

  @override
  void initState() {
    super.initState();
    _date = context.read<AppState>().dayClock.today();
    context.read<AnalyticsService>().logScreenView(
      AnalyticsValues.screenCreateTask,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _checklistController.dispose();
    super.dispose();
  }

  bool get _canAddChecklist => _checklist.length < AppRules.maxChecklistItems;

  void _addChecklistItem() {
    final text = _checklistController.text.trim();
    if (text.isEmpty || !_canAddChecklist) return;
    setState(() => _checklist.add(text));
    _checklistController.clear();
  }

  void _removeChecklistItem(int index) {
    setState(() => _checklist.removeAt(index));
  }

  Future<void> _pickDate() async {
    final today = context.read<AppState>().dayClock.today();
    final last = DateTime(
      today.year + AppRules.maxScheduleYears,
      today.month,
      today.day,
    );
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: last,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final draft = TaskDraft(
      title: title,
      checklist: List.unmodifiable(_checklist),
      date: _date,
      time: _time,
      repeatKind: _repeatKind,
      weekDays: _repeatKind == TaskRepeatKind.weekly ? _weekDays : const [],
      tag: _tag,
    );
    final state = context.read<AppState>();
    if (state.hasReachedFreeTaskLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).freeTaskLimitNotice),
        ),
      );
      return;
    }
    state.addTask(draft);
    // Capture before leaving: this context is gone after pop/go.
    if (isPreviousRouteHome(context)) {
      context.pop();
    } else {
      context.go('/home');
    }
    state.requestTaskOverview();
  }

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final palette = state.palette;
    final time = _time;

    return CreateFormScaffold(
      title: l10n.createTaskTitle,
      bottom: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _titleController,
        builder: (context, value, _) {
          final hasTitle = value.text.trim().isNotEmpty;
          return FormPrimaryButton(
            label: l10n.formSubmit,
            onPressed: hasTitle ? _submit : null,
          );
        },
      ),
      children: [
        if (state.isLightCapReached)
          LightCapNotice(message: l10n.lightCapReachedNotice),
        FormSection(
          label: l10n.formTitleLabel,
          child: FormTextField(
            controller: _titleController,
            hintText: l10n.formTitleHint,
            textInputAction: TextInputAction.next,
          ),
        ),
        FormSection(
          label: l10n.formChecklistLabel,
          child: ChecklistEditor(
            controller: _checklistController,
            items: _checklist,
            canAdd: _canAddChecklist,
            onAdd: _addChecklistItem,
            onRemove: _removeChecklistItem,
          ),
        ),
        FormSection(
          label: l10n.formDateTimeLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormValueRow(
                label: l10n.formDateLabel,
                value: _formatDate(_date),
                onTap: _pickDate,
                trailing: Icon(
                  Icons.calendar_today,
                  size: AppSpacing.formIconSize,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.formRowGap),
              FormValueRow(
                label: l10n.formTimeLabel,
                value: time == null ? l10n.formTimeNone : _formatTime(time),
                isPlaceholder: time == null,
                onTap: _pickTime,
                trailing: time == null
                    ? Icon(
                        Icons.access_time,
                        size: AppSpacing.formIconSize,
                        color: palette.textPrimary,
                      )
                    : IconButton(
                        onPressed: () => setState(() => _time = null),
                        tooltip: l10n.a11yRemoveItem,
                        icon: const Icon(Icons.close),
                        iconSize: AppSpacing.formSmallIconSize,
                        color: palette.textPrimary,
                        visualDensity: VisualDensity.compact,
                      ),
              ),
            ],
          ),
        ),
        FormSection(
          label: l10n.formRepeatLabel,
          child: RepeatSelectField(
            kind: _repeatKind,
            date: _date,
            weekDays: _weekDays,
            onChanged: (kind) => setState(() => _repeatKind = kind),
            onWeekDaysChanged: (days) => setState(() => _weekDays = days),
          ),
        ),
        FormSection(
          label: l10n.formTagLabel,
          child: TagSelectField(
            selected: _tag,
            onChanged: (tag) => setState(() => _tag = tag),
          ),
        ),
      ],
    );
  }
}
