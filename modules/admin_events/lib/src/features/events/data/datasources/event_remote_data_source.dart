import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_events_list_events` and `admin_events_get_event`: answers with the
/// generated client's types or throws what it throws (a `DioException`).
abstract class EventRemoteDataSource {
  Future<AdminEventPageResponse> list({
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    String? query,
    String? organizerId,
    EventState? state,
    EventType? type,
    bool? postReviewFlagged,
    DateTime? startFrom,
    DateTime? startTo,
  });

  Future<AdminEventResponse> get(String eventId);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(as: EventRemoteDataSource, env: [AdminBackend.realEnvironment])
class EventRemoteDataSourceImpl implements EventRemoteDataSource {
  EventRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminEventPageResponse> list({
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    String? query,
    String? organizerId,
    EventState? state,
    EventType? type,
    bool? postReviewFlagged,
    DateTime? startFrom,
    DateTime? startTo,
  }) => _api.adminEvents.adminEventsListEvents(
    pageNumber: pageNumber,
    limit: limit,
    sortKey: sortKey,
    sortingMethod: sortingMethod,
    q: query,
    organizerId: organizerId,
    state: state == null ? null : [state],
    type: type,
    postReviewFlagged: postReviewFlagged,
    startFrom: startFrom?.toUtc().toIso8601String(),
    startTo: startTo?.toUtc().toIso8601String(),
  );

  @override
  Future<AdminEventResponse> get(String eventId) =>
      _api.adminEvents.adminEventsGetEvent(eventId: eventId);
}
