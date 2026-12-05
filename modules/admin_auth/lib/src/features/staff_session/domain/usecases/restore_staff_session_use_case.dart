import 'dart:async';

import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/staff_session/domain/analytics/staff_session_events.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_refresh_token_invalid_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_superseded_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the shell's session: without an access token in memory (a page
/// load or reload) it first refreshes with the cookie (D-8); then it reads
/// the staff member from `admin_auth_get_current_staff` (BRQ-13 R11).
///
/// Right(null): nobody is signed in (no valid refresh cookie).
/// Left(StaffSessionEndedFailure): the server ended the session.
/// Left(other): the session could not be verified (transport); retry.
@lazySingleton
class RestoreStaffSessionUseCase extends UseCase<StaffMember?, NoParams> {
  RestoreStaffSessionUseCase(this._repository);

  final StaffSessionRepository _repository;

  @override
  FutureEither<StaffMember?> call(NoParams params) async {
    final result = await _restore();
    unawaited(
      Analytics.track(
        StaffSessionUseCaseEvent.restored(
          properties: {
            'session_state': result.fold(
              (failure) => switch (failure) {
                StaffSessionEndedFailure(:final reason) =>
                  'ended_${reason.name}',
                _ => 'failed',
              },
              (staff) => staff == null ? 'missing' : 'authenticated',
            ),
          },
        ),
      ),
    );
    return result;
  }

  Future<Either<Failure, StaffMember?>> _restore() async {
    if (_accessToken == null) {
      final refreshed = await _repository.refresh();
      final failure = refreshed.fold((failure) => failure, (_) => null);
      if (failure is StaffRefreshTokenInvalidFailure ||
          failure is StaffSessionSupersededFailure) {
        return const Right(null);
      }
      // Nothing is open yet; this keeps the reason for the sign-in screen.
      if (failure is StaffSessionEndedFailure) {
        _repository.endSession(failure.reason);
      }
      if (failure != null) return Left(failure);
    }

    final current = await _repository.currentStaff();
    return current.fold((failure) {
      if (failure is StaffSessionEndedFailure) {
        _repository.endSession(failure.reason);
        return Left(failure);
      }
      // A 401 renewal that failed has already ended the session.
      if (_accessToken == null) {
        return Left(
          StaffSessionEndedFailure(
            source: failure.source,
            reason:
                _repository.lastEndReason.getOrElse(() => null) ??
                StaffSessionEndReason.revoked,
          ),
        );
      }
      return Left(failure);
    }, Right.new);
  }

  /// An unreadable token reads as no open session.
  String? get _accessToken => _repository.accessToken.getOrElse(() => null);
}
