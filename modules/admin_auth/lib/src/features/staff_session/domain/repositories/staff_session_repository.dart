import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:core/core.dart';

/// The staff session: access token and staff member in memory, the
/// refresh token in the httpOnly cookie the browser sends (D-8).
abstract class StaffSessionRepository {
  /// The access token of the open session, or null when none is open.
  String? get accessToken;

  /// Whether [token] was issued to the open session (it may since have been
  /// renewed); false for a token of an ended or another session.
  bool isTokenOfOpenSession(String? token);

  /// Why the server ended the last session, until a session opens again or
  /// the staff member signs out.
  StaffSessionEndReason? get lastEndReason;

  /// Emits each time an open session is ended by [endSession].
  Stream<StaffSessionEndReason> get sessionEnded;

  /// `admin_auth_refresh_token`; opens the session with the new token.
  /// Concurrent calls share one request. Fails with
  /// `StaffSessionEndedFailure`, `StaffRefreshTokenInvalidFailure` or the
  /// transport failure.
  FutureEither<StaffMember> refresh();

  /// `admin_auth_get_current_staff`; keeps the staff member in the session.
  FutureEither<StaffMember> currentStaff();

  /// `admin_auth_sign_out` (its failure is ignored), then drops the session.
  Future<void> signOut();

  /// Drops the session, keeps [reason] as [lastEndReason] and, when a
  /// session was open, emits [reason] on [sessionEnded].
  void endSession(StaffSessionEndReason reason);
}
