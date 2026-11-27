import 'dart:async';

import 'package:admin_auth/src/features/session/domain/analytics/session_events.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SignOutUseCase extends UseCase<void, NoParams> {
  SignOutUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<void> call(NoParams params) async {
    final result = await _repository.signOut();
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          SignOutUseCaseEvent.failure(
            properties: {
              if (failure case BackendFailure(:final message))
                AnalyticsPropertyKeys.failureMessage: message,
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (_) => unawaited(Analytics.track(SignOutUseCaseEvent.success())),
    );
    return result;
  }
}
