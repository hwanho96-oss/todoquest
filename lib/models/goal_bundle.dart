import '../core/app_rules.dart';

/// What a goal bundle measures: a counted amount or minutes of time.
enum GoalKind { amount, time }

/// Window a goal item's target is counted over.
enum GoalPeriod { week, month }

/// One tracked goal inside a [GoalBundle]. Values are whole numbers.
class GoalItem {
  const GoalItem({
    required this.id,
    required this.name,
    required this.period,
    required this.target,
    required this.unit,
    required this.step,
  });

  final String id;
  final String name;
  final GoalPeriod period;

  /// Amount to reach within [period].
  final int target;

  /// Amount unit (e.g. "ml"). Empty for [GoalKind.time] — shown as minutes.
  final String unit;

  /// Amount added or removed per tap.
  final int step;

  bool isValidFor(GoalKind kind) =>
      name.trim().isNotEmpty &&
      target > 0 &&
      step > 0 &&
      (kind == GoalKind.time || unit.trim().isNotEmpty);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'period': period.name,
    'target': target,
    'unit': unit,
    'step': step,
  };

  factory GoalItem.fromJson(Map<String, dynamic> json) => GoalItem(
    id: json['id'] as String,
    name: json['name'] as String,
    period: GoalPeriod.values.asNameMap()[json['period']] ?? GoalPeriod.week,
    target: json['target'] as int,
    unit: json['unit'] as String? ?? '',
    step: json['step'] as int,
  );
}

/// A named group of [GoalItem]s sharing one [GoalKind].
class GoalBundle {
  const GoalBundle({
    required this.id,
    required this.name,
    required this.kind,
    this.tagId,
    required this.items,
    required this.createdAt,
  });

  final String id;
  final String name;
  final GoalKind kind;
  final String? tagId;
  final List<GoalItem> items;
  final DateTime createdAt;

  /// Whether the bundle can be saved (also used to enable the form button).
  bool get isValid =>
      name.trim().isNotEmpty &&
      items.isNotEmpty &&
      items.length <= AppRules.maxBundleItems &&
      items.every((item) => item.isValidFor(kind));

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'tagId': tagId,
    'items': [for (final item in items) item.toJson()],
    'createdAt': createdAt.toIso8601String(),
  };

  factory GoalBundle.fromJson(Map<String, dynamic> json) => GoalBundle(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: GoalKind.values.asNameMap()[json['kind']] ?? GoalKind.amount,
    tagId: json['tagId'] as String?,
    items: List.unmodifiable([
      for (final item in json['items'] as List)
        GoalItem.fromJson(item as Map<String, dynamic>),
    ]),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
