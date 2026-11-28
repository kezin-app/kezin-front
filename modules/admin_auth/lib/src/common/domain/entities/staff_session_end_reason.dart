/// Why the server ended a staff session without the staff member signing
/// out (BRQ-13 A16, R11).
enum StaffSessionEndReason {
  /// 30 minutes without activity (`SESSION_IDLE_EXPIRED`).
  idle,

  /// Signed out everywhere, role changed, account disabled or suspended,
  /// or the refresh token is no longer valid (`SESSION_REVOKED` and the
  /// other refresh refusals).
  revoked,
}
