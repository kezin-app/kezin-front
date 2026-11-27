import 'package:admin_auth/src/common/domain/entities/staff_member.dart';

/// Interim admin session on the in-memory staff session that sign-in
/// opens. Replaced by `staff_session` (refresh, idle, server sign-out) in
/// story 201.4.
abstract class SessionRepository {
  StaffMember? currentStaff();

  /// Clears the in-memory session (server sign-out comes in 201.4).
  Future<void> signOut();
}
