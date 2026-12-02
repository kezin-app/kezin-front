import 'package:client_events/src/features/event_organizer/data/api/event_requests/kezin_event_requests_api.dart'
    as api;
import 'package:client_events/src/features/event_organizer/data/datasources/join_request_remote_data_source.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_decision.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_outcome.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_closed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_not_pending_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/join_request_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: JoinRequestRepository)
class JoinRequestRepositoryImpl implements JoinRequestRepository {
  JoinRequestRepositoryImpl(this._remote);

  final JoinRequestRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        final details = failure.details;
        if (failure is BackendFailure && details != null) {
          return Left(switch (details.errorCode) {
            'JOIN_REQUEST_NOT_PENDING' ||
            'JOIN_REQUEST_NOT_FOUND' => JoinRequestNotPendingFailure(
              source: failure.source,
              details: details,
            ),
            'EVENT_ALREADY_STARTED' ||
            'EVENT_NOT_JOINABLE' => JoinRequestClosedFailure(
              source: failure.source,
              details: details,
            ),
            _ => failure,
          });
        }
        return Left(failure);
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }

  JoinRequestDecision _decision(api.RequestDecision response) =>
      JoinRequestDecision(
        outcome: switch (response.outcome) {
          'waitlisted' => JoinRequestOutcome.waitlisted,
          'declined' => JoinRequestOutcome.declined,
          _ => JoinRequestOutcome.going,
        },
        waitlistPosition: response.waitlistPosition,
      );

  @override
  FutureEither<List<JoinRequest>> list(String eventId) => _guard(
    'list',
    () async => [
      for (final item in (await _remote.list(eventId)).items)
        JoinRequest(
          participationId: item.participationId,
          name: item.person.displayName,
          avatarUrl: item.person.avatar?.url,
          requestedAt: DateTime.tryParse(item.requestedAt ?? ''),
        ),
    ],
  );

  @override
  FutureEither<JoinRequestDecision> approve(
    String eventId,
    String participationId,
  ) => _guard(
    'approve',
    () async => _decision(await _remote.approve(eventId, participationId)),
  );

  @override
  FutureEither<JoinRequestDecision> decline(
    String eventId,
    String participationId,
  ) => _guard(
    'decline',
    () async => _decision(await _remote.decline(eventId, participationId)),
  );
}
