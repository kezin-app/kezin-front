import 'package:core/core.dart';

/// `EVENT_NOT_FOUND` (404): the event is unknown, hidden, unavailable or
/// the organizer blocked the viewer; the answer never says which (BRQ-03 A8,
/// BRQ-01 AC14, A20).
final class EventNotFoundFailure extends Failure {
  const EventNotFoundFailure({required super.source, super.details});
}
