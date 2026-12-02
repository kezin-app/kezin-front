import 'package:core/core.dart';

/// `EVENT_CONTENT_PROHIBITED` (422): a clear stop-word match; the reason
/// cites rule P19 (BRQ-04 S5.2, AC11).
final class EventContentProhibitedFailure extends Failure {
  const EventContentProhibitedFailure({required super.source, super.details});
}
