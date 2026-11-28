/// What one queue row stands for (`AdminReportQueueItemKind`).
enum QueueItemKind {
  /// One case.
  singleCase,

  /// Duplicate reports on one target, grouped in one item (BRQ-13 A3).
  caseGroup,

  /// The one-tap invitation reports of one sender (BRQ-13 S9).
  invitationFile,
}
