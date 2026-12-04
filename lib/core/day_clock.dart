/// Single source of truth for "today" relative to a configurable day start.
///
/// Example: if [dayStartHour] is 4, then 03:30 still belongs to the previous
/// calendar day, and a new "quest day" begins at 04:00.
class DayClock {
  const DayClock({this.dayStartHour = 0, this.dayStartMinute = 0});

  /// Hour (0–23) when a new day begins.
  final int dayStartHour;

  /// Minute (0–59) when a new day begins.
  final int dayStartMinute;

  Duration get _dayStartOffset =>
      Duration(hours: dayStartHour, minutes: dayStartMinute);

  /// Shifts [dateTime] so that comparisons align with [dayStartHour].
  DateTime shift(DateTime dateTime) => dateTime.subtract(_dayStartOffset);

  /// Calendar date of the quest-day that contains [dateTime].
  DateTime dayOf(DateTime dateTime) {
    final shifted = shift(dateTime);
    return DateTime(shifted.year, shifted.month, shifted.day);
  }

  /// Quest-day for the current wall-clock time.
  DateTime today({DateTime? now}) => dayOf(now ?? DateTime.now());

  /// Whether [a] and [b] fall on the same quest-day.
  bool isSameDay(DateTime a, DateTime b) {
    final da = dayOf(a);
    final db = dayOf(b);
    return da.year == db.year && da.month == db.month && da.day == db.day;
  }

  /// Whether [dateTime] is on today's quest-day.
  bool isToday(DateTime dateTime, {DateTime? now}) =>
      isSameDay(dateTime, now ?? DateTime.now());

  /// Whole quest-days from [from] to [to] (can be negative).
  int daysBetween(DateTime from, DateTime to) {
    final a = dayOf(from);
    final b = dayOf(to);
    return b.difference(a).inDays;
  }

  /// Adventure day number (1-based) since [firstLaunch].
  int adventureDayNumber(DateTime firstLaunch, {DateTime? now}) {
    final days = daysBetween(firstLaunch, now ?? DateTime.now());
    return days < 0 ? 1 : days + 1;
  }
}
