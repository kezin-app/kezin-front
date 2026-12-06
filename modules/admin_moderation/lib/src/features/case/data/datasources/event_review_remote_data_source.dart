import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/models/event_review_remote_response.dart';
import 'package:injectable/injectable.dart';

/// `admin_events_get_event`, read for the review routing of an event:
/// answers with the response or throws what the generated client throws (a
/// `DioException`).
abstract class EventReviewRemoteDataSource {
  Future<EventReviewRemoteResponse> getEventReview(String eventId);
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: EventReviewRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class EventReviewRemoteDataSourceImpl implements EventReviewRemoteDataSource {
  EventReviewRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<EventReviewRemoteResponse> getEventReview(String eventId) async =>
      EventReviewRemoteResponse.fromEvent(
        await _api.adminEvents.adminEventsGetEvent(eventId: eventId),
      );
}
