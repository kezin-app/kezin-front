import 'package:core/core.dart';

/// `EVENT_RESTRICTION_AFTER_JOIN` (409): a restriction cannot be added after
/// people joined; the event is cancelled and created again (BRQ-04 A9).
final class EventRestrictionAfterJoinFailure extends Failure {
  const EventRestrictionAfterJoinFailure({
    required super.source,
    super.details,
  });
}
