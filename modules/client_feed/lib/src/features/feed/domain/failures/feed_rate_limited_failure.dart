import 'package:core/core.dart';

/// `RATE_LIMITED` (429): "Too many requests, try again in a minute"
/// (BRQ-03 A7, BRQ-01 A2).
final class FeedRateLimitedFailure extends Failure {
  const FeedRateLimitedFailure({required super.source, super.details});
}
