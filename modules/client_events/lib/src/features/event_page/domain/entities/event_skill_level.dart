/// The informational skill level of an event (BRQ-04 R5); never a join
/// restriction.
enum EventSkillLevel {
  any,
  beginner,
  intermediate,
  advanced;

  /// Null for an unknown key: the line is left out.
  static EventSkillLevel? fromKey(String? key) => switch (key) {
    'any' => any,
    'beginner' => beginner,
    'intermediate' => intermediate,
    'advanced' => advanced,
    _ => null,
  };
}
