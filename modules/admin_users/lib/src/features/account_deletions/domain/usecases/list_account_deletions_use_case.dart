import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/domain/repositories/account_deletion_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists every deletion job against its deadline, earliest due date first
/// (BRQ-13 R8, A11). Super admin, Admin and Support (read-only) see it;
/// a moderator is refused without a request. The server stays the authority
/// (`403`).
@lazySingleton
class ListAccountDeletionsUseCase extends UseCase<AccountDeletionPage, int> {
  ListAccountDeletionsUseCase(this._repository, this._session);

  final AccountDeletionRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AccountDeletionPage> call(int params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.moderator) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final result = await _repository.list(page: params < 1 ? 1 : params);
    unawaited(result.trackUsersUseCase('list_account_deletions'));
    return result;
  }
}
