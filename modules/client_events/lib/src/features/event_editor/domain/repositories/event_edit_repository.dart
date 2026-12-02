import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:core/core.dart';

/// Reads an own event for editing and saves it (`events_get_event` organizer
/// view, `events_update_event`).
abstract interface class EventEditRepository {
  FutureEither<EventEditSnapshot> load(String eventId);

  FutureEither<EventUpdateResult> update(
    String eventId,
    EventDraft draft, {
    required String? cityId,
  });
}
