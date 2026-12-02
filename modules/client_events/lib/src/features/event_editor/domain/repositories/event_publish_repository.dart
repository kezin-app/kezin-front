import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:core/core.dart';

/// Creates and publishes the device Draft (`events_create_event`).
abstract interface class EventPublishRepository {
  /// [cityId] is the city of the event; the Draft's `clientDraftId` makes a
  /// retry idempotent.
  FutureEither<PublishResult> create(
    EventDraft draft, {
    required String cityId,
  });
}
