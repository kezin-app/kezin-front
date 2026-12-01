/// Rules the place operations share (BRQ-13 S6).
abstract final class PlaceRules {
  /// The reason of an archive or a restore, 5 to 1000 characters
  /// (`AdminPlaceReasonRequest`).
  static const reasonMinLength = 5;
  static const reasonMaxLength = 1000;

  /// How many places one list page holds.
  static const pageSize = 20;
}
