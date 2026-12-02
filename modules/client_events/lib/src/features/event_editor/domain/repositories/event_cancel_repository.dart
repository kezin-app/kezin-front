import 'package:client_events/src/features/event_editor/domain/entities/cancel_reason.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_cancel_result.dart';
import 'package:core/core.dart';

/// Cancels an own event (`events_cancel_event`).
abstract interface class EventCancelRepository {
  FutureEither<EventCancelResult> cancel(
    String eventId, {
    required CancelReason reason,
    String? text,
  });
}
