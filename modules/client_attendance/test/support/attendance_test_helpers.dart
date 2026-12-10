import 'package:client_attendance/client_attendance.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

export 'package:client_attendance/client_attendance.dart'
    show ClientAttendanceLocalizations;

/// The organizer of every seeded event.
const organizer = ClientViewer.signedIn(userId: 'org-1');

/// A going participant (also the default non-organizer viewer).
const going = ClientViewer.signedIn(userId: 'me-1');

/// A signed-in user with no relation to the event.
const stranger = ClientViewer.signedIn(userId: 'stranger-1');

/// The time windows of an event (BRQ-06 R2, R3) relative to now.
enum EventTime {
  /// More than 1 h before the start: no QR yet, check-off not open.
  farBefore,

  /// Less than 1 h before the start: the QR works, check-off not open.
  soonBefore,

  /// Running: both work.
  running,

  /// 3 h after the end: QR expired, check-off still open.
  afterQr,

  /// 25 h after the end: both closed.
  afterDeadline,
}

/// Seeds `e-1` (organizer `org-1`) at [time].
FakeAttendanceEvent seedEventAt(
  EventTime time, {
  bool cancelled = false,
  FakeJoinMode joinMode = FakeJoinMode.open,
  int capacity = 50,
  List<FakeAttendee>? attendees,
  String id = 'e-1',
}) {
  final now = DateTime.now();
  final (start, end) = switch (time) {
    EventTime.farBefore => (
      now.add(const Duration(hours: 3)),
      now.add(const Duration(hours: 5)),
    ),
    EventTime.soonBefore => (
      now.add(const Duration(minutes: 30)),
      now.add(const Duration(hours: 2, minutes: 30)),
    ),
    EventTime.running => (
      now.subtract(const Duration(minutes: 30)),
      now.add(const Duration(hours: 2)),
    ),
    EventTime.afterQr => (
      now.subtract(const Duration(hours: 6)),
      now.subtract(const Duration(hours: 3)),
    ),
    EventTime.afterDeadline => (
      now.subtract(const Duration(hours: 30)),
      now.subtract(const Duration(hours: 25)),
    ),
  };
  return GetIt.instance<FakeAttendanceRemoteDataSource>().seedEvent(
    id: id,
    organizerId: 'org-1',
    startsAt: start,
    endsAt: end,
    cancelled: cancelled,
    joinMode: joinMode,
    capacity: capacity,
    attendees: attendees,
  );
}

FakeAttendanceRemoteDataSource get server =>
    GetIt.instance<FakeAttendanceRemoteDataSource>();

Future<ClientAttendanceLocalizations> l10nFor(Locale locale) =>
    ClientAttendanceLocalizations.delegate.load(locale);

/// The button of an answer page or bottom bar with [label].
Finder buttonLabelled(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(KezinButton),
);

Finder get anyAnswerPage => find.byType(KezinAnswerPage);

Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  for (
    var elapsed = Duration.zero;
    elapsed < duration;
    elapsed += const Duration(milliseconds: 100)
  ) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
