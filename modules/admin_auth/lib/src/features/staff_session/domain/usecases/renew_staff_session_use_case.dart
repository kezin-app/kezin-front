import 'dart:async';

import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/staff_session/domain/analytics/staff_session_events.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_refresh_token_invalid_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

class RenewStaffSessionParams {
  const RenewStaffSessionParams({
    required this.sentToken,
    required this.errorCode,
  });

  /// The access token the failed request carried.
  final String? sentToken;

  /// The `error_code` of its `401`.
  final String? errorCode;
}

/// Decides what a `401` on a `StaffBearer` call means (BRQ-13 A16; D-8,
/// D-10). Right(true): a fresh access token is held, send the request
/// again. Right(false): let it fail; the session may have ended.
///
/// - no open session: false (signed out or ended meanwhile);
/// - the session already holds another token: true when the failed request
///   carried an earlier token of this session (renewed meanwhile), false
///   when it came from another session;
/// - `SESSION_IDLE_EXPIRED` / `SESSION_REVOKED`: end the session, false;
/// - otherwise (`TOKEN_EXPIRED`, `INVALID_TOKEN`, …): one refresh, shared
///   by concurrent calls; a refused refresh ends the session (idle, or
///   revoked for every other refusal); a transport failure keeps it.
@lazySingleton
class RenewStaffSessionUseCase extends UseCase<bool, RenewStaffSessionParams> {
  RenewStaffSessionUseCase(this._repository);

  final StaffSessionRepository _repository;

  @override
  FutureEither<bool> call(RenewStaffSessionParams params) async {
    final outcome = await _renew(params);
    unawaited(
      Analytics.track(
        StaffSessionUseCaseEvent.renewed(
          properties: {
            'outcome': outcome,
            AnalyticsPropertyKeys.errorCode: params.errorCode,
          },
        ),
      ),
    );
    return Right(outcome == 'renewed' || outcome == 'renewed_meanwhile');
  }

  Future<String> _renew(RenewStaffSessionParams params) async {
    // An unreadable token reads as no open session.
    final current = _repository.accessToken.getOrElse(() => null);
    if (current == null) return 'no_session';
    if (current != params.sentToken) {
      // A token of an earlier or another session must not be retried with
      // the current session's credentials.
      return _repository
              .isTokenOfOpenSession(params.sentToken)
              .getOrElse(() => false)
          ? 'renewed_meanwhile'
          : 'other_session';
    }

    switch (params.errorCode) {
      case 'SESSION_IDLE_EXPIRED':
        _repository.endSession(StaffSessionEndReason.idle);
        return 'ended_idle';
      case 'SESSION_REVOKED':
        _repository.endSession(StaffSessionEndReason.revoked);
        return 'ended_revoked';
    }

    final refreshed = await _repository.refresh();
    return refreshed.fold((failure) {
      final reason = switch (failure) {
        StaffSessionEndedFailure(:final reason) => reason,
        StaffRefreshTokenInvalidFailure() => StaffSessionEndReason.revoked,
        _ => null,
      };
      if (reason == null) return 'refresh_failed';
      _repository.endSession(reason);
      return 'ended_${reason.name}';
    }, (_) => 'renewed');
  }
}
