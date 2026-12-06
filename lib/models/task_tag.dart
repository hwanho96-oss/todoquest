/// Fixed task categories. [id] is the stable persisted value.
enum TaskTag {
  exercise('exercise'),
  study('study'),
  health('health'),
  daily('daily'),
  etc('etc');

  const TaskTag(this.id);

  final String id;

  /// Tag for a persisted [id], or null when unknown.
  static TaskTag? fromId(String? id) {
    for (final tag in values) {
      if (tag.id == id) return tag;
    }
    return null;
  }
}
