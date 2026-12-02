import 'package:client_events/src/features/event_page/domain/entities/event_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/rules/resolve_organizer_attendance.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_fixtures.dart';

void main() {
  final event = eventDetail();
  final start = fixtureStart;
  final end = event.endAt ?? fixtureStart;

  OrganizerAttendance? at(DateTime now) =>
      resolveOrganizerAttendance(event: event, now: now);

  test('the QR code works from start - 1 h to end + 2 h (BRQ-06 R2)', () {
    expect(
      at(start.subtract(const Duration(hours: 1, minutes: 1)))?.qr,
      QrAvailability.notYet,
    );
    expect(
      at(start.subtract(const Duration(hours: 1)))?.qr,
      QrAvailability.offered,
    );
    expect(
      at(end.add(const Duration(hours: 2)))?.qr,
      QrAvailability.offered,
    );
    expect(
      at(end.add(const Duration(hours: 2, minutes: 1)))?.qr,
      QrAvailability.closed,
    );
  });

  test('Who was there opens at the start and is read-only from end + 24 h', () {
    expect(
      at(start.subtract(const Duration(minutes: 1)))?.checkOff,
      CheckOffAvailability.notYet,
    );
    expect(at(start)?.checkOff, CheckOffAvailability.open);
    expect(
      at(end.add(const Duration(hours: 23)))?.checkOff,
      CheckOffAvailability.open,
    );
    expect(
      at(end.add(const Duration(hours: 24)))?.checkOff,
      CheckOffAvailability.readOnly,
    );
  });

  test('a cancelled event has no attendance (A9)', () {
    expect(
      resolveOrganizerAttendance(
        event: eventDetail(state: EventLifecycle.cancelled),
        now: start,
      ),
      isNull,
    );
  });
}
