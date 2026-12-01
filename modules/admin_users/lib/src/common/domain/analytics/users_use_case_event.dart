import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Analytics of the mutating use cases of the users module. Anonymous and
/// aggregated: never a user, staff or request identifier, a name, a phone,
/// an e-mail address, a code, a reason or a link (project rule 3; BRQ-13
/// R7, R14).
final class UsersUseCaseEvent extends AnalyticsEvent {
  const UsersUseCaseEvent({required super.name, super.properties});

  factory UsersUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => UsersUseCaseEvent(
    name: 'admin_users_${useCase}_usecase_success',
    properties: properties,
  );

  factory UsersUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => UsersUseCaseEvent(
    name: 'admin_users_${useCase}_usecase_failure',
    properties: properties,
  );
}

/// Tracks the outcome of a use case without any identifier.
extension UsersUseCaseTrackX<T> on Either<Failure, T> {
  Future<void> trackUsersUseCase(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => Analytics.track(
    fold(
      (failure) => UsersUseCaseEvent.failure(
        useCase,
        properties: {
          ...?properties,
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      ),
      (_) => UsersUseCaseEvent.success(useCase, properties: properties),
    ),
  );
}
