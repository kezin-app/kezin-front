import 'package:client_events/src/features/event_page/domain/entities/event_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';

/// How long before the start the QR code works (BRQ-06 R2).
const Duration qrOpensBeforeStart = Duration(hours: 1);

/// How long after the end the QR code works (BRQ-06 R2).
const Duration qrClosesAfterEnd = Duration(hours: 2);

/// How long after the end "Who was there" can be changed (BRQ-06 R3).
const Duration checkOffClosesAfterEnd = Duration(hours: 24);

/// What the Organizer can do about attendance on the event page right now
/// (BRQ-06 S1, S2, R2, R3, A7, A9), from the event's own times: the QR window
/// is [start - 1 h, end + 2 h] and "Who was there" is open from the start; it
/// is read-only from end + 24 h. Null for a cancelled event (A9) or one
/// without times.
OrganizerAttendance? resolveOrganizerAttendance({
  required EventPageDetail event,
  required DateTime now,
}) {
  if (event.state == EventLifecycle.cancelled) return null;
  final start = event.startAt;
  final end = event.endAt;
  if (start == null || end == null) return null;
  final qr = now.isBefore(start.subtract(qrOpensBeforeStart))
      ? QrAvailability.notYet
      : now.isAfter(end.add(qrClosesAfterEnd))
      ? QrAvailability.closed
      : QrAvailability.offered;
  final checkOff = now.isBefore(start)
      ? CheckOffAvailability.notYet
      : now.isBefore(end.add(checkOffClosesAfterEnd))
      ? CheckOffAvailability.open
      : CheckOffAvailability.readOnly;
  return OrganizerAttendance(qr: qr, checkOff: checkOff);
}
