/// The limits the users contract sets on what staff type (BRQ-13 R6, R7).
abstract final class AdminUsersRules {
  /// A reason logged with an action: 5 to 1000 characters
  /// (`AdminReasonRequest`).
  static const reasonMinLength = 5;
  static const reasonMaxLength = 1000;

  /// The reason of a legal hold: 5 to 500 characters
  /// (`AdminLegalHoldCreateRequest`).
  static const holdReasonMaxLength = 500;

  /// The note of a data-subject request: up to 1000 characters.
  static const noteMaxLength = 1000;

  /// The verification code the person reads back: six digits.
  static const codeLength = 6;

  /// Rows per page of a list of this module.
  static const pageSize = 20;

  /// Whether [reason], trimmed, fits 5 to [max] characters.
  static bool isValidReason(String reason, {int max = reasonMaxLength}) {
    final length = reason.trim().length;
    return length >= reasonMinLength && length <= max;
  }
}
