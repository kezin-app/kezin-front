import 'package:client_events/src/features/event_organizer/data/datasources/event_roster_remote_data_source.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/release_result.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/roster_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/waitlist_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_closed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/release_not_yet_allowed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/waitlist_event_full_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventRosterRepository)
class EventRosterRepositoryImpl implements EventRosterRepository {
  EventRosterRepositoryImpl(this._remote);

  final EventRosterRemoteDataSource _remote;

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
            'RELEASE_NOT_YET_ALLOWED' => ReleaseNotYetAllowedFailure(
              source: failure.source,
              details: details,
            ),
            'EVENT_FULL' => WaitlistEventFullFailure(
              source: failure.source,
              details: details,
            ),
            'EVENT_ALREADY_STARTED' => JoinRequestClosedFailure(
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

  @override
  FutureEither<List<RosterEntry>> roster(String eventId) => _guard(
    'roster',
    () async => [
      for (final item in (await _remote.roster(eventId)).items)
        RosterEntry(
          participationId: item.participationId,
          name: item.person.displayName,
          avatarUrl: item.person.avatar?.url,
          confirmed: item.confirmationStatus == 'confirmed',
        ),
    ],
  );

  @override
  FutureEither<ReleaseResult> releaseUnconfirmed(String eventId) => _guard(
    'release',
    () async {
      final result = await _remote.release(eventId);
      return ReleaseResult(
        released: result.releasedCount,
        promoted: result.promotedCount,
      );
    },
  );

  @override
  FutureEither<List<WaitlistEntry>> waitlist(String eventId) => _guard(
    'waitlist',
    () async => [
      for (final item in (await _remote.waitlist(eventId)).items)
        WaitlistEntry(
          entryId: item.waitlistEntryId,
          position: item.position,
          name: item.person.displayName,
          avatarUrl: item.person.avatar?.url,
        ),
    ],
  );

  @override
  FutureEither<Unit> promote(String eventId, String entryId) => _guard(
    'promote',
    () async {
      await _remote.promote(eventId, entryId);
      return unit;
    },
  );
}
