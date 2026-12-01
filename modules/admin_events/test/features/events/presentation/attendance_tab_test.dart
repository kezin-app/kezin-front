import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_attendance_use_case.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance/attendance_bloc.dart';
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/event_fixtures.dart';
import '../../../helpers/events_harness.dart';

class _MockGet extends Mock implements GetEventUseCase {}

class _MockAttendance extends Mock implements GetEventAttendanceUseCase {}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockGet get;
  late _MockAttendance attendance;

  setUpAll(() => registerFallbackValue(''));

  setUp(() {
    get = _MockGet();
    attendance = _MockAttendance();
    when(() => get(any())).thenAnswer(
      (_) async => Right(staffEvent(state: EventLifecycle.completed)),
    );
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(
          participants: [
            attendanceParticipant(
              'Timur B.',
              id: 'u1',
              record: attendanceRecord(
                methods: const [AttendanceMethod.qr, AttendanceMethod.checkoff],
              ),
            ),
            attendanceParticipant('Ainur Z.', id: 'u2'),
            attendanceParticipant(
              'Ruslan N.',
              id: 'u3',
              record: attendanceRecord(
                id: 'record-3',
                methods: const [AttendanceMethod.moderator],
                by: 'Dana',
                kind: AttendanceActorKind.moderator,
              ),
              corrections: [attendanceCorrection()],
            ),
          ],
        ),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    final event = EventBloc(get, now: () => fixtureNow)
      ..add(const EventStartedEvent('event-1'));
    addTearDown(event.close);
    final tab = AttendanceBloc(attendance);
    addTearDown(tab.close);
    await pumpEventsScreen(
      tester,
      providers: [
        BlocProvider<EventBloc>.value(value: event),
        BlocProvider<AttendanceBloc>.value(value: tab),
      ],
      child: const EventView(),
    );
  }

  Future<void> openTab(WidgetTester tester) async {
    await tester.tap(find.text('Attendance'));
    await settle(tester);
  }

  testWidgets('the card has a Details and an Attendance tab', (tester) async {
    await pump(tester);

    expect(find.byType(KezinTabs), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    // The tab reads nothing until it is opened.
    verifyNever(() => attendance(any()));
  });

  testWidgets('a cancelled event has no Attendance tab', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(staffEvent(state: EventLifecycle.cancelled)),
    );
    await pump(tester);

    expect(find.byType(KezinTabs), findsNothing);
    expect(find.text('Attendance'), findsNothing);
  });

  testWidgets('lists the Organizer record first, then every participant', (
    tester,
  ) async {
    await pump(tester);
    await openTab(tester);

    expect(find.text('Aigerim S. (Organizer)'), findsWidgets);
    expect(find.text('Automatic record, read-only'), findsOneWidget);
    expect(find.text('Timur B.'), findsOneWidget);
    expect(find.text('Ainur Z.'), findsOneWidget);
    expect(find.text('QR code, Check-off by the Organizer'), findsOneWidget);
    expect(find.text('No record'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Aigerim S. (Organizer)').first).dy,
      lessThan(tester.getTopLeft(find.text('Timur B.')).dy),
    );
  });

  testWidgets("the Organizer's automatic record has no control", (
    tester,
  ) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(
          editable: false,
          readOnlyReason: AttendanceReadOnlyReason.roleReadOnly,
        ),
      ),
    );
    await pump(tester);
    await openTab(tester);

    // No add or remove, edit or delete anywhere on a read-only table.
    for (final label in ['Add record', 'Remove record', 'Edit', 'Delete']) {
      expect(find.widgetWithText(KezinButton, label), findsNothing);
    }
    expect(find.byType(KezinAttendanceTable), findsOneWidget);
  });

  testWidgets('earlier corrections show who, when and why', (tester) async {
    await pump(tester);
    await openTab(tester);

    expect(find.textContaining('Added · Dana (Moderator) · '), findsOneWidget);
    expect(
      find.text('The Organizer confirmed by message.'),
      findsOneWidget,
    );
    expect(find.text('Dana (Moderator)'), findsWidgets);
  });

  testWidgets('the facts show the recording status and the records', (
    tester,
  ) async {
    await pump(tester);
    await openTab(tester);

    expect(find.text('Not recorded'), findsOneWidget);
    expect(find.text('Participant records'), findsOneWidget);
    expect(find.text('Confirmations'), findsOneWidget);
  });

  testWidgets('inside the window the tab says the Organizer corrects', (
    tester,
  ) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(
          editable: false,
          readOnlyReason: AttendanceReadOnlyReason.insideWindow,
          status: EventRecordingStatus.pending,
        ),
      ),
    );
    await pump(tester);
    await openTab(tester);

    final closes = DateFormat.yMMMd('en')
        .add_Hm()
        .format(fixtureNow.subtract(const Duration(hours: 6)).toLocal());
    expect(find.text('Read-only until $closes'), findsOneWidget);
    expect(
      find.textContaining('The Organizer corrects the records in the app'),
      findsOneWidget,
    );
  });

  testWidgets('Support is told its role reads attendance only', (tester) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(
          editable: false,
          readOnlyReason: AttendanceReadOnlyReason.roleReadOnly,
        ),
      ),
    );
    await pump(tester);
    await openTab(tester);

    expect(find.text('Your role reads attendance only'), findsOneWidget);
    expect(find.text('Timur B.'), findsOneWidget);
  });

  testWidgets('an event with no attendance says so', (tester) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ATTENDANCE_NOT_AVAILABLE')),
    );
    await pump(tester);
    await openTab(tester);

    expect(find.text('Attendance is not available'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);
    await openTab(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });

  testWidgets('a failure shows a retry that reads the tab again', (
    tester,
  ) async {
    var calls = 0;
    when(() => attendance(any())).thenAnswer((_) async {
      calls++;
      return calls == 1
          ? Left(_failure(500, 'INTERNAL'))
          : Right(eventAttendance());
    });
    await pump(tester);
    await openTab(tester);
    expect(find.text('Attendance did not load'), findsOneWidget);

    await tester.tap(find.widgetWithText(KezinButton, 'Try again'));
    await settle(tester);

    expect(find.text('Timur B.'), findsOneWidget);
  });

  testWidgets('going back to Details and again does not read twice', (
    tester,
  ) async {
    await pump(tester);
    await openTab(tester);
    await tester.tap(find.text('Details'));
    await settle(tester);
    expect(find.text('Review routing'), findsOneWidget);

    await openTab(tester);

    verify(() => attendance('event-1')).called(1);
  });
}
