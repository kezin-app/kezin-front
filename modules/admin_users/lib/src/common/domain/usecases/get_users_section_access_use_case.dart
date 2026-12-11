import 'package:admin_users/src/common/domain/entities/users_section_access.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Tells which screens of the users section the signed-in role may open
/// (BRQ-13 4.2, R11); none of the restricted ones without a session. The
/// server stays the authority; this only hides what a role cannot use.
///
/// Reads the session held in memory, so it answers at once and cannot fail.
@lazySingleton
class GetUsersSectionAccessUseCase {
  GetUsersSectionAccessUseCase(this._session);

  final AdminStaffSessionContract _session;

  UsersSectionAccess call() {
    final role = _session.currentStaff?.role;
    return UsersSectionAccess(
      canSeeDeletions: role != null && role != AdminStaffRole.moderator,
      canSeeStaffAccounts: role == AdminStaffRole.superAdmin,
    );
  }
}
