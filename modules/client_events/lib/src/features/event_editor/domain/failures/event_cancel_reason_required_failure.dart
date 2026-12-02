import 'package:core/core.dart';

/// A cancellation without a reason, or `other` without text (BRQ-04 S3.1,
/// AC7); nothing was sent.
final class EventCancelReasonRequiredFailure extends Failure {
  const EventCancelReasonRequiredFailure({
    required super.source,
    super.details,
  });
}
