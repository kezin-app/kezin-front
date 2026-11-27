import 'dart:async';

import 'package:admin_auth/src/features/session/domain/analytics/session_events.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

typedef GetCurrentSessionParams = ({
  ApiCancelToken? cancelToken,
  Duration? timeout,
});

/// The signed-in admin, or null; `accessDenied` when stored tokens belong to
/// someone who may not use the admin (the session is then cleared).
typedef GetCurrentSessionResult = ({User? user, bool accessDenied});

/// Roles allowed into the admin (an allowlist: a new role stays out).
const _staffRoles = {UserRole.admin, UserRole.superAdmin};

/// Interim session check: no stored session means signed out; a user who is
/// not staff or not active is denied and their tokens are cleared.
@lazySingleton
class GetCurrentSessionUseCase
    extends UseCase<GetCurrentSessionResult, GetCurrentSessionParams> {
  GetCurrentSessionUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<GetCurrentSessionResult> call(GetCurrentSessionParams params) {
    final result = _getCurrentSession(cancelToken: params.cancelToken);
    final timeout = params.timeout;
    return timeout == null
        ? result
        : result.timeout(
            timeout,
            onTimeout: () {
              params.cancelToken?.cancel();
              return const Left(
                TimeoutFailure(
                  source: 'GetCurrentSessionUseCase.timeout',
                  details: FailureDetails(statusCode: 0),
                ),
              );
            },
          );
  }

  FutureEither<GetCurrentSessionResult> _getCurrentSession({
    ApiCancelToken? cancelToken,
  }) async {
    if (!await _repository.hasSession()) {
      _trackSuccess('missing');
      return const Right((user: null, accessDenied: false));
    }

    final result = await _repository.getCurrentUser(cancelToken: cancelToken);
    return result.fold(
      (failure) {
        if (failure.details?.type != FailureType.silent) {
          unawaited(
            Analytics.track(
              GetCurrentSessionUseCaseEvent.failure(
                properties: {
                  if (failure case BackendFailure(:final message))
                    AnalyticsPropertyKeys.failureMessage: message,
                  AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                  AnalyticsPropertyKeys.failureSource: failure.source,
                },
              ),
            ),
          );
        }
        return Left(failure);
      },
      (user) async {
        if (!_staffRoles.contains(user.role) ||
            user.status != UserStatus.active) {
          await _repository.clearSession();
          _trackSuccess('access_denied');
          return const Right((user: null, accessDenied: true));
        }
        _trackSuccess('authenticated');
        return Right((user: user, accessDenied: false));
      },
    );
  }

  void _trackSuccess(String sessionState) {
    unawaited(
      Analytics.track(
        GetCurrentSessionUseCaseEvent.success(
          properties: {'session_state': sessionState},
        ),
      ),
    );
  }
}
