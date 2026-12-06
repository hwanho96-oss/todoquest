import '../../l10n/app_localizations.dart';
import '../../models/task_tag.dart';

/// Localized display name for [tag].
String tagLabel(AppLocalizations l10n, TaskTag tag) {
  return switch (tag) {
    TaskTag.exercise => l10n.tagExercise,
    TaskTag.study => l10n.tagStudy,
    TaskTag.health => l10n.tagHealth,
    TaskTag.daily => l10n.tagDaily,
    TaskTag.etc => l10n.tagEtc,
  };
}
