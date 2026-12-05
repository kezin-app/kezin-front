import 'dart:async';

import 'package:admin_auth/src/features/staff_session/domain/analytics/staff_session_events.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Signs out: `admin_auth_sign_out` (the server clears the cookie, D-8),
/// then the access token is dropped from memory.
@lazySingleton
class SignOutStaffUseCase extends UseCase<void, NoParams> {
  SignOutStaffUseCase(this._repository);

  final StaffSessionRepository _repository;

  @override
  FutureEither<void> call(NoParams params) async {
    // The session is dropped on this device whatever the server answers.
    await _repository.signOut();
    unawaited(Analytics.track(StaffSessionUseCaseEvent.signedOut()));
    return const Right(null);
  }
}
