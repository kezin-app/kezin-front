/// Whose items the queue lists.
enum QueueAssigneeFilter {
  /// Everyone's.
  anyone,

  /// The signed-in staff member's (`assignee_staff_id`).
  me,

  /// Nobody's (`unassigned`).
  unassigned,
}
