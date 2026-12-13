import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Whether the signed-in role may apply moderation actions: everyone but
/// Support, which is read-only (BRQ-13 4.2). The server stays the authority.
@lazySingleton
class GetActionAccessUseCase extends UseCase<bool, NoParams> {
  GetActionAccessUseCase(this._session);

  final AdminStaffSessionContract _session;

  @override
  FutureEither<bool> call(NoParams params) async {
    final staff = _session.currentStaff;
    return Right(staff != null && staff.role != AdminStaffRole.support);
  }
}
