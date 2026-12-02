import 'package:client_events/src/features/event_organizer/data/api/event_requests/kezin_event_requests_api.dart';
import 'package:injectable/injectable.dart';

/// The roster and waitlist operations of the generated `/v1` client.
abstract interface class EventRosterRemoteDataSource {
  Future<RosterPage> roster(String eventId);

  Future<ReleaseResult> release(String eventId);

  Future<WaitlistPage> waitlist(String eventId);

  Future<Promotion> promote(String eventId, String entryId);
}

@Singleton(as: EventRosterRemoteDataSource)
class EventRosterRemoteDataSourceImpl implements EventRosterRemoteDataSource {
  EventRosterRemoteDataSourceImpl(this._api);

  final KezinEventRequestsApi _api;

  @override
  Future<RosterPage> roster(String eventId) =>
      _api.participations.participationsListRoster(
        eventId: eventId,
        limit: 100,
      );

  @override
  Future<ReleaseResult> release(String eventId) =>
      _api.participations.participationsReleaseUnconfirmed(eventId: eventId);

  @override
  Future<WaitlistPage> waitlist(String eventId) =>
      _api.participations.participationsListWaitlist(
        eventId: eventId,
        limit: 100,
      );

  @override
  Future<Promotion> promote(String eventId, String entryId) =>
      _api.participations.participationsPromoteWaitlistEntry(
        eventId: eventId,
        waitlistEntryId: entryId,
      );
}
