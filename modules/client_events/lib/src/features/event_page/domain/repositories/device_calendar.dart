import 'package:client_events/src/features/event_page/domain/entities/calendar_entry.dart';

/// The OS calendar (BRQ-08 S3): opens its "new event" dialog with the entry.
abstract interface class DeviceCalendar {
  /// True when the person saved the entry. False when they closed the
  /// dialog or calendar access is denied; the plugin does not tell the two
  /// apart.
  Future<bool> add(CalendarEntry entry);
}
