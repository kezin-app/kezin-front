import 'package:admin_api/admin_api.dart' show AdminApiFailure;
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
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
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
  late List<String> opened;
  late _MockAttendance attendance;
  late AttendanceBloc tab;

  setUp(() {
    get = _MockGet();
    opened = [];
    attendance = _MockAttendance();
    when(() => get(any())).thenAnswer((_) async => Right(staffEvent()));
  });

  Future<void> pump(WidgetTester tester, {Locale? locale}) async {
    final bloc = EventBloc(get, now: () => fixtureNow)
      ..add(const EventStartedEvent('event-1'));
    addTearDown(bloc.close);
    tab = AttendanceBloc(attendance);
    addTearDown(tab.close);
    await pumpEventsScreen(
      tester,
      opener: AdminPathOpener(opened.add),
      locale: locale ?? const Locale('en'),
      providers: [
        BlocProvider<EventBloc>.value(value: bloc),
        BlocProvider<AttendanceBloc>.value(value: tab),
      ],
      child: const EventView(),
    );
  }

  setUpAll(() => registerFallbackValue(''));

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows every staff section of an event', (tester) async {
    await pump(tester);

    expect(find.text('Board games at the cafe'), findsWidgets);
    for (final section in [
      'Event',
      'Review routing',
      'Description and photos',
      'State history',
      'Edits',
    ]) {
      expect(find.text(section), findsWidgets, reason: section);
    }
    expect(find.text('Event id: event-1'), findsOneWidget);
    expect(find.text('Aigerim S.'), findsOneWidget);
    expect(find.text('Russian, Kazakh'), findsOneWidget);
    expect(
      find.text('6 going, 6 confirmed, 1 waitlisted, 2 pending'),
      findsOneWidget,
    );
    expect(find.text('Come and join us. Bring a friend.'), findsOneWidget);
    expect(find.text('Public'), findsOneWidget);
  });

  testWidgets('the review routing shows reasons and both deadlines', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Pilot period'), findsOneWidget);
    expect(find.text('Target deadline'), findsOneWidget);
    expect(find.text('Maximum deadline'), findsOneWidget);
    // The server's deadlines, written as dates and never counted down here.
    String local(DateTime value) =>
        DateFormat.yMMMd('en').add_Hm().format(value.toLocal());
    expect(
      find.text(local(fixtureNow.add(const Duration(hours: 19)))),
      findsOneWidget,
    );
    expect(
      find.text(local(fixtureNow.add(const Duration(hours: 43)))),
      findsOneWidget,
    );
    expect(find.text('Always reviewed'), findsWidgets);
  });

  testWidgets('a post-review flag is written and marked', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(
          review: const EventReviewRouting(
            reasons: [EventReviewReason.stopWordAmbiguous],
            alwaysReview: false,
            requestedAt: null,
            targetDueAt: null,
            dueAt: null,
            postReviewFlagged: true,
            reviewCaseId: null,
          ),
        ),
      ),
    );
    await pump(tester);

    expect(find.text('Flagged after publication'), findsWidgets);
    expect(find.text('Stop word, unclear'), findsOneWidget);
  });

  testWidgets('a Private Event shows its address to staff', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(staffEvent(kind: EventKind.private)),
    );
    await pump(tester);

    expect(find.text('Address (shown to staff only)'), findsOneWidget);
    expect(find.text('Abay Avenue 150, flat 12'), findsOneWidget);
    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('a cancelled event shows who cancelled and why', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(
          state: EventLifecycle.cancelled,
          cancellation: EventCancellationInfo(
            reasonCode: 'organizer_cannot_attend',
            reasonText: 'I am ill, sorry.',
            cancelledBy: EventCancelledBy.organizer,
            countedInReputation: true,
            cancelledAt: fixtureNow.subtract(const Duration(hours: 4)),
          ),
        ),
      ),
    );
    await pump(tester);

    expect(find.text('Return, hiding and cancellation'), findsOneWidget);
    expect(find.text('Cancelled by'), findsOneWidget);
    expect(find.text('The organizer cannot attend'), findsOneWidget);
    expect(find.text('I am ill, sorry.'), findsOneWidget);
    expect(find.text('Counted in reputation'), findsOneWidget);
  });

  testWidgets('a hidden event shows the hiding reason', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(
          state: EventLifecycle.hidden,
          hiddenReason: 'A stop word matched the description.',
          returnReason: 'Add a photo.',
        ),
      ),
    );
    await pump(tester);

    expect(find.text('A stop word matched the description.'), findsOneWidget);
    expect(find.text('Add a photo.'), findsOneWidget);
  });

  testWidgets('an event with no reasons has no status section', (tester) async {
    await pump(tester);

    expect(find.text('Return, hiding and cancellation'), findsNothing);
  });

  testWidgets('the history lists the states in order with who moved them', (
    tester,
  ) async {
    await pump(tester);

    final draft = tester.getTopLeft(find.text('Draft')).dy;
    final published = tester.getTopLeft(find.text('Published').last).dy;
    expect(draft, lessThan(published));
    expect(find.textContaining('System'), findsWidgets);
    expect(find.text('Passed the automatic rules.'), findsOneWidget);
    expect(find.text('From: Draft'), findsOneWidget);
  });

  testWidgets('the history and the edits have no edit or delete control', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(
          changes: [
            EventChange(
              changedFields: const ['title', 'start_at'],
              changedAt: fixtureNow.subtract(const Duration(days: 1)),
              withinTwoHoursOfStart: true,
              countedAsCancellation: true,
            ),
          ],
        ),
      ),
    );
    await pump(tester);

    expect(find.text('title, start_at'), findsOneWidget);
    expect(find.text('Within two hours of the start'), findsOneWidget);
    expect(find.text('Counted as a cancellation'), findsOneWidget);
    for (final label in ['Edit', 'Delete', 'Remove']) {
      expect(find.widgetWithText(KezinButton, label), findsNothing);
    }
  });

  testWidgets('the description is shown as written, in its own language', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(description: 'Приходите играть в настольные игры!'),
      ),
    );
    await pump(tester);

    expect(find.text('Приходите играть в настольные игры!'), findsOneWidget);
  });

  testWidgets('links to the review case and the Organizer show when openable', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(
          review: const EventReviewRouting(
            reasons: [],
            alwaysReview: true,
            requestedAt: null,
            targetDueAt: null,
            dueAt: null,
            postReviewFlagged: false,
            reviewCaseId: 'case-1',
          ),
        ),
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Open the review case'));
    await tester.tap(find.text("Open the Organizer's profile"));
    await settle(tester);

    expect(opened, [
      AdminModerationPaths.caseOf('case-1'),
      AdminUsersPaths.profileOf('10000000-0000-4000-8000-000000000001'),
    ]);
  });

  testWidgets('a missing event shows "Event not found"', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Left(_failure(404, 'EVENT_NOT_FOUND')),
    );
    await pump(tester);

    expect(find.text('Event not found'), findsOneWidget);
  });

  testWidgets('a malformed id offers the way back, not a retry', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Left(_failure(422, 'VALIDATION_FAILED')),
    );
    await pump(tester);

    expect(find.text('Event not found'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Try again'), findsNothing);
  });

  testWidgets('a recording status changed by a correction reads the card '
      'again', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        staffEvent(recordingStatus: EventRecordingStatus.recorded),
      ),
    );
    when(() => attendance(any())).thenAnswer(
      (_) async => Right(
        eventAttendance(),
      ),
    );
    await pump(tester);
    verify(() => get('event-1')).called(1);

    tab.add(const AttendanceStartedEvent('event-1'));
    await settle(tester);

    verify(() => get('event-1')).called(1);
  });

  testWidgets('a 403 shows "Not available for your role"', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });

  testWidgets('a failure shows a retry that reads the card again', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);
    expect(find.text('Events did not load'), findsOneWidget);

    when(() => get(any())).thenAnswer((_) async => Right(staffEvent()));
    await tester.tap(find.widgetWithText(KezinButton, 'Try again'));
    await settle(tester);

    expect(find.text('State history'), findsOneWidget);
  });

  testWidgets('the Kazakh interface writes the sections in Kazakh', (
    tester,
  ) async {
    await pump(tester, locale: const Locale('kk'));

    expect(find.text('Күйлер тарихы'), findsOneWidget);
    expect(find.text('Тексеру бағыты'), findsOneWidget);
  });
}
