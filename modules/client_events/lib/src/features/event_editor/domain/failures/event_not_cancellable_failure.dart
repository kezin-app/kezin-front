import 'package:core/core.dart';

/// `EVENT_NOT_CANCELLABLE` (409): the event is already cancelled or over.
final class EventNotCancellableFailure extends Failure {
  const EventNotCancellableFailure({required super.source, super.details});
}
