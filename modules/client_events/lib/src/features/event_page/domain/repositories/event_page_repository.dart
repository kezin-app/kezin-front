import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:core/core.dart';

/// Reads one event page (`events_get_event`).
abstract interface class EventPageRepository {
  FutureEither<EventPageDetail> getEvent(String eventId);
}
