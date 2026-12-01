import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of the feed to their typed failures by
/// `details.error_code` (never by message text). Any other code, and every
/// transport failure, stays as it is.
extension FeedFailureMapper on Failure {
  Failure toFeedFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'RATE_LIMITED' => FeedRateLimitedFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
