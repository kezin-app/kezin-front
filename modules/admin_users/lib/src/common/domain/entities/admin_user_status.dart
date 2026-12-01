/// The status of an account as the staff list shows it: derived by the
/// server from the account's active holds, highest precedence first
/// (deleted, deletion requested, banned, suspended, active; BRQ-13 S3
/// step 1; BRQ-01 4.6).
enum AdminUserStatus {
  active,
  suspended,
  banned,
  deletionRequested,
  deleted;

  /// Suspended and banned accounts are the "Blocked" filter's.
  bool get isBlocked => this == suspended || this == banned;
}
