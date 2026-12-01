import 'package:core/core.dart';

/// `RATE_LIMITED` (429): "Too many requests, try again in a minute"
/// (BRQ-01 A2, BRQ-03 A7).
final class EventPageRateLimitedFailure extends Failure {
  const EventPageRateLimitedFailure({required super.source, super.details});
}
