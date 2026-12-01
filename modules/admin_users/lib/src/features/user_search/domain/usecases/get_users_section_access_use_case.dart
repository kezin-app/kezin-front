import 'package:admin_users/src/features/user_search/domain/entities/users_section_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Tells which screens of the users section the signed-in role may open
/// (BRQ-13 4.2, R11). The server stays the authority; this only hides what a
/// role cannot use.
@lazySingleton
class GetUsersSectionAccessUseCase
    extends UseCase<UsersSectionAccess, NoParams> {
  GetUsersSectionAccessUseCase(this._session);

  final AdminStaffSessionContract _session;

  @override
  FutureEither<UsersSectionAccess> call(NoParams params) async {
    final staff = _session.currentStaff;
    if (staff == null) {
      return Left(UnauthorizedFailure(source: '$runtimeType.call'));
    }
    final role = staff.role;
    return Right(
      UsersSectionAccess(
        canSeeDeletions: role != AdminStaffRole.moderator,
        canSeeStaffAccounts: role == AdminStaffRole.superAdmin,
      ),
    );
  }
}
