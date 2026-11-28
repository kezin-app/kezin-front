import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/models/event_review_remote_response.dart';

/// `admin_events_get_event`, read for the review routing of an event:
/// answers with the response or throws what the generated client throws (a
/// `DioException`).
abstract class EventReviewRemoteDataSource {
  Future<EventReviewRemoteResponse> getEventReview(String eventId);
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the events backend does not exist, so
/// `FakeEventReviewRemoteDataSource` serves [EventReviewRemoteDataSource].
/// When the backend exists, register this one
/// (`@Singleton(as: EventReviewRemoteDataSource)`) and drop the fake.
class EventReviewRemoteDataSourceImpl implements EventReviewRemoteDataSource {
  EventReviewRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<EventReviewRemoteResponse> getEventReview(String eventId) async =>
      EventReviewRemoteResponse.fromEvent(
        await _api.adminEvents.adminEventsGetEvent(eventId: eventId),
      );
}
