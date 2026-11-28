import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:core/core.dart';

abstract class EventReviewRepository {
  /// `admin_events_get_event`: the review routing of [eventId]. Fails with a
  /// core `Failure`; the server's `details.error_code` says why
  /// (`EVENT_NOT_FOUND`, `FORBIDDEN`).
  FutureEither<EventReview> getReview(String eventId);
}
