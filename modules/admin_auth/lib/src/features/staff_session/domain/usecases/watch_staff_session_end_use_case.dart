import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The ends of open sessions found while the shell works (a `401` during
/// any request), so the shell can show the sign-in screen with the reason.
@lazySingleton
class WatchStaffSessionEndUseCase
    implements StreamUseCase<StaffSessionEndReason, NoParams> {
  WatchStaffSessionEndUseCase(this._repository);

  final StaffSessionRepository _repository;

  @override
  StreamEither<StaffSessionEndReason> connect(NoParams params) =>
      _repository.sessionEnded;

  @override
  Future<void> disconnect() async {
    // Nothing to release: cancelling the subscription is enough.
  }
}
