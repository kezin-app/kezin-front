import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_page_rate_limited_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of the event page to their typed failures by
/// `details.error_code` (never by message text). Any other code, and every
/// transport failure, stays as it is.
extension EventPageFailureMapper on Failure {
  Failure toEventPageFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'EVENT_NOT_FOUND' => EventNotFoundFailure(
        source: source,
        details: details,
      ),
      'RATE_LIMITED' => EventPageRateLimitedFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
