import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:core/core.dart';

abstract interface class EventRepository {
  /// `admin_events_list_events`.
  FutureEither<EventSummaryPage> list({
    required int page,
    required EventFilter filter,
  });

  /// `admin_events_get_event`.
  FutureEither<StaffEvent> get(String eventId);
}
