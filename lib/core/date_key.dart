/// `YYYY-MM-DD` key for a calendar [day] (time-of-day ignored).
String dateKey(DateTime day) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-'
      '${two(day.month)}-${two(day.day)}';
}

/// Parses a [dateKey] string; null when missing or malformed.
DateTime? parseDateKey(String? key) {
  if (key == null) return null;
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}
