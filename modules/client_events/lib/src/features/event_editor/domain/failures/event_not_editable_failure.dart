import 'package:core/core.dart';

/// `EVENT_NOT_EDITABLE` or `EVENT_ALREADY_STARTED` (409): the event can no
/// longer be changed.
final class EventNotEditableFailure extends Failure {
  const EventNotEditableFailure({required super.source, super.details});
}
