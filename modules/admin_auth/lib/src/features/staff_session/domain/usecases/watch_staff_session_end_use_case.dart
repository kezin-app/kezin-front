import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:injectable/injectable.dart';

/// The ends of open sessions found while the shell works (a `401` during
/// any request), so the shell can show the sign-in screen with the reason.
@lazySingleton
class WatchStaffSessionEndUseCase {
  WatchStaffSessionEndUseCase(this._repository);

  final StaffSessionRepository _repository;

  Stream<StaffSessionEndReason> call() => _repository.sessionEnded;
}
