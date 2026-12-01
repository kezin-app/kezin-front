import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/usecases/create_attendance_correction_use_case.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_attendance_use_case.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance/attendance_bloc.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance_correction/attendance_correction_bloc.dart';
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_page.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/event_fixtures.dart';
import '../../../helpers/events_harness.dart';

class _MockGet extends Mock implements GetEventUseCase {}

class _MockAttendance extends Mock implements GetEventAttendanceUseCase {}

class _MockCreate extends Mock implements CreateAttendanceCorrectionUseCase {}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

EventAttendance _tab({
  EventRecordingStatus status = EventRecordingStatus.notRecorded,
  bool withRecord = false,
}) => eventAttendance(
  status: status,
  participants: [
    attendanceParticipant(
      'Timur B.',
      id: 'u1',
      record: withRecord ? attendanceRecord() : null,
    ),
    attendanceParticipant('Ainur Z.', id: 'u2', record: attendanceRecord()),
  ],
);

void main() {
  late _MockGet get;
  late _MockAttendance attendance;
  late _MockCreate create;
  late AdminRouteRegistry registry;
  late List<AdminCaseRouteContract> openedCases;

  setUpAll(() {
    registerFallbackValue('');
    registerFallbackValue(
      const AttendanceCorrectionRequest(
        eventId: 'e',
        userId: 'u',
        action: AttendanceCorrectionAction.add,
        reason: 'reason',
      ),
    );
  });

  setUp(() {
    get = _MockGet();
    attendance = _MockAttendance();
    create = _MockCreate();
    openedCases = [];
    registry = AdminRouteRegistry()
      ..register<AdminCaseRouteContract>(openedCases.add);
    when(() => get(any())).thenAnswer(
      (_) async => Right(staffEvent(state: EventLifecycle.completed)),
    );
    when(() => attendance(any())).thenAnswer((_) async => Right(_tab()));
  });

  Future<void> pump(WidgetTester tester, {String? caseId}) async {
    final event = EventBloc(get, now: () => fixtureNow)
      ..add(const EventStartedEvent('event-1'));
    addTearDown(event.close);
    final tab = AttendanceBloc(attendance);
    addTearDown(tab.close);
    final correction = AttendanceCorrectionBloc(create);
    addTearDown(correction.close);
    await pumpEventsScreen(
      tester,
      registry: registry,
      providers: [
        BlocProvider<EventBloc>.value(value: event),
        BlocProvider<AttendanceBloc>.value(value: tab),
        BlocProvider<AttendanceCorrectionBloc>.value(value: correction),
      ],
      child: BlocBuilder<EventBloc, EventState>(
        builder: (context, state) => switch (state.event) {
          final event? => EventPage(
            event: event,
            loadedAt: fixtureNow,
            refreshing: false,
            caseId: caseId,
          ),
          null => const SizedBox.shrink(),
        },
      ),
    );
    await tester.tap(find.text('Attendance'));
    await settle(tester);
  }

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(KezinDialog<bool>), matching: finder);

  Finder reasonField() => inDialog(find.byType(EditableText));

  AttendanceCorrectionRequest sent() =>
      verify(() => create(captureAny())).captured.single
          as AttendanceCorrectionRequest;

  Future<void> openAdd(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(KezinButton, 'Add record'));
    await settle(tester);
  }

  Future<void> saveWith(
    WidgetTester tester,
    String reason,
    String label,
  ) async {
    await tester.enterText(reasonField(), reason);
    await tester.tap(inDialog(find.widgetWithText(KezinButton, label)));
    await settle(tester);
  }

  testWidgets('an editable tab offers add for no record and remove for one', (
    tester,
  ) async {
    await pump(tester);

    expect(find.widgetWithText(KezinButton, 'Add record'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Remove record'), findsOneWidget);
    expect(find.text('Actions'), findsOneWidget);
    // The Organizer's automatic record has none: two participants, two buttons.
    expect(find.byType(KezinButton), findsNWidgets(2 + _extraButtons));
  });

  testWidgets('a read-only tab has no controls', (tester) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(
          editable: false,
          readOnlyReason: AttendanceReadOnlyReason.insideWindow,
        ),
      ),
    );
    await pump(tester);

    expect(find.widgetWithText(KezinButton, 'Add record'), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Remove record'), findsNothing);
    expect(find.text('Actions'), findsNothing);
  });

  testWidgets('add: the reason is required and nothing is sent without it', (
    tester,
  ) async {
    await pump(tester);

    await openAdd(tester);
    await tester.tap(inDialog(find.widgetWithText(KezinButton, 'Add record')));
    await settle(tester);

    verifyNever(() => create(any()));
    expect(find.text('Write a reason of 5 to 500 characters.'), findsOneWidget);
    expect(find.byType(KezinDialog<bool>), findsOneWidget);
    // The tab is unchanged.
    expect(find.text('Record added.'), findsNothing);
    verify(() => attendance('event-1')).called(1);
  });

  testWidgets('add: sends the participant, the reason and no case', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer(
      (_) async => Right(
        _tab(status: EventRecordingStatus.recorded, withRecord: true),
      ),
    );
    await pump(tester);

    await openAdd(tester);
    expect(find.text('Add a record for Timur B.'), findsOneWidget);
    await saveWith(tester, 'The Organizer confirmed by message.', 'Add record');

    final request = sent();
    expect(request.action, AttendanceCorrectionAction.add);
    expect(request.userId, 'u1');
    expect(request.eventId, 'event-1');
    expect(request.reason, 'The Organizer confirmed by message.');
    expect(request.caseId, isNull);
    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(find.text('Record added.'), findsOneWidget);
  });

  testWidgets(
    'a saved correction reads the server again and shows its status',
    (
      tester,
    ) async {
      var reads = 0;
      when(() => attendance(any())).thenAnswer((_) async {
        reads++;
        return Right(
          reads == 1
              ? _tab()
              : _tab(status: EventRecordingStatus.recorded, withRecord: true),
        );
      });
      when(() => create(any())).thenAnswer(
        (_) async => Right(
          _tab(status: EventRecordingStatus.recorded, withRecord: true),
        ),
      );
      await pump(tester);
      expect(find.text('Not recorded'), findsOneWidget);

      await openAdd(tester);
      await saveWith(
        tester,
        'The Organizer confirmed by message.',
        'Add record',
      );

      // The tab reloaded from the server and the event is recorded now.
      expect(reads, 2);
      expect(find.text('Not recorded'), findsNothing);
      expect(find.text('Recorded'), findsWidgets);
      expect(find.widgetWithText(KezinButton, 'Add record'), findsNothing);
    },
  );

  testWidgets('remove: sends the remove action for that participant', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer((_) async => Right(_tab()));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Remove record'));
    await settle(tester);
    expect(find.text('Remove the record of Ainur Z.'), findsOneWidget);
    await saveWith(
      tester,
      'Did not attend, per the Organizer.',
      'Remove record',
    );

    final request = sent();
    expect(request.action, AttendanceCorrectionAction.remove);
    expect(request.userId, 'u2');
    expect(find.text('Record removed.'), findsOneWidget);
  });

  testWidgets('the case link is attached to the correction', (tester) async {
    when(() => create(any())).thenAnswer((_) async => Right(_tab()));
    await pump(tester, caseId: 'case-77');

    expect(find.text('Opened from a dispute case'), findsOneWidget);
    await openAdd(tester);
    expect(
      find.text('The correction is linked to the dispute case.'),
      findsOneWidget,
    );
    await saveWith(tester, 'The Organizer confirmed by message.', 'Add record');

    expect(sent().caseId, 'case-77');
  });

  testWidgets('the moderator returns to the case from the tab', (tester) async {
    await pump(tester, caseId: 'case-77');

    await tester.tap(find.widgetWithText(KezinButton, 'Return to the case'));
    await settle(tester);

    expect(openedCases.single.caseId, 'case-77');
  });

  testWidgets('no case banner without a case', (tester) async {
    await pump(tester);

    expect(find.text('Opened from a dispute case'), findsNothing);
    expect(find.text('Return to the case'), findsNothing);
  });

  for (final entry in {
    'ATTENDANCE_AUTHOR_RECORD_LOCKED': (
      409,
      "The Organizer's automatic record cannot be changed.",
    ),
    'ADMIN_CASE_LINK_INVALID': (
      422,
      'The dispute case does not match this event.',
    ),
  }.entries) {
    testWidgets('${entry.key} shows its message and keeps the dialog', (
      tester,
    ) async {
      when(() => create(any())).thenAnswer(
        (_) async => Left(_failure(entry.value.$1, entry.key)),
      );
      await pump(tester);

      await openAdd(tester);
      await saveWith(
        tester,
        'The Organizer confirmed by message.',
        'Add record',
      );

      expect(find.byType(KezinDialog<bool>), findsOneWidget);
      expect(find.text(entry.value.$2), findsOneWidget);
      expect(find.text('The record was not changed'), findsOneWidget);
    });
  }

  testWidgets('a server refusal of the reason shows on the field', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer(
      (_) async => Left(
        _failure(422, 'ATTENDANCE_CORRECTION_REASON_REQUIRED'),
      ),
    );
    await pump(tester);

    await openAdd(tester);
    await saveWith(tester, 'The Organizer confirmed by message.', 'Add record');

    expect(find.text('Write a reason of 5 to 500 characters.'), findsOneWidget);
    expect(find.text('The record was not changed'), findsNothing);
  });

  for (final entry in {
    'ATTENDANCE_USER_NOT_PARTICIPANT':
        'This person was not a participant of the event, so they cannot get a '
        'record.',
    'ATTENDANCE_RECORD_ALREADY_EXISTS':
        'This person already has a record. The tab is reloaded.',
    'ATTENDANCE_CORRECTION_WINDOW_OPEN':
        'The Organizer can still correct the records in the app. The tab is '
        'reloaded.',
  }.entries) {
    testWidgets('${entry.key} closes the dialog, says why and reloads', (
      tester,
    ) async {
      when(() => create(any())).thenAnswer(
        (_) async => Left(_failure(409, entry.key)),
      );
      await pump(tester);

      await openAdd(tester);
      await saveWith(
        tester,
        'The Organizer confirmed by message.',
        'Add record',
      );

      expect(find.byType(KezinDialog<bool>), findsNothing);
      expect(find.text(entry.value), findsOneWidget);
      verify(() => attendance('event-1')).called(2);
    });
  }

  testWidgets('cancel closes the dialog with no request', (tester) async {
    await pump(tester);

    await openAdd(tester);
    await tester.tap(inDialog(find.widgetWithText(KezinButton, 'Cancel')));
    await settle(tester);

    verifyNever(() => create(any()));
    expect(find.byType(KezinDialog<bool>), findsNothing);
  });

  testWidgets('a correction entry has no edit or delete control', (
    tester,
  ) async {
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(
          participants: [
            attendanceParticipant(
              'Ruslan N.',
              id: 'u3',
              corrections: [attendanceCorrection()],
            ),
          ],
        ),
      ),
    );
    await pump(tester);

    expect(find.textContaining('Added · '), findsOneWidget);
    for (final label in ['Edit', 'Delete', 'Edit correction']) {
      expect(find.widgetWithText(KezinButton, label), findsNothing);
    }
  });
}

/// The buttons of the card outside the table: refresh and back.
const _extraButtons = 2;
