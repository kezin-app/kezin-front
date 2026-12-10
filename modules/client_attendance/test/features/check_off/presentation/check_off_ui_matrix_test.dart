import 'package:client_attendance/client_attendance.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/attendance_test_helpers.dart';

/// Who may open «Кто был» (BRQ-06 S2 step 1, 4.2): the Organizer only.
final _viewerMatrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the participant rows',
    brq: 'BRQ-06 S2 step 1',
    when: {organizer},
    finder: () => find.byType(KezinParticipantRow),
  ),
  ShownWhen(
    'the counter',
    brq: 'BRQ-06 S2 step 2, R11, AC14',
    when: {organizer},
    finder: () => find.byType(KezinAttendanceSummary),
  ),
  ShownWhen(
    'the "Done" action',
    brq: 'BRQ-06 S2 step 2',
    when: {organizer},
    finder: () => find.byType(KezinBottomActionBar),
  ),
];

List<FakeAttendee> _people() => [
  FakeAttendee(userId: 'u-2', name: 'Arman', methods: {'qr'}),
  FakeAttendee(userId: 'u-3', name: 'Dana', methods: {'checkoff'}),
  FakeAttendee(userId: 'u-4', name: 'Bota'),
  // A waitlisted and a pending user are never listed (R3, AC7).
  FakeAttendee(
    userId: 'w-1',
    name: 'Waitlisted Zhan',
    membership: FakeMembership.waitlisted,
  ),
  FakeAttendee(
    userId: 'p-1',
    name: 'Pending Asel',
    membership: FakeMembership.pending,
  ),
];

Finder _box(String userId) => find.descendant(
  of: find.byKey(ValueKey(userId)),
  matching: find.byType(KezinCheckbox),
);

bool _ticked(WidgetTester tester, String userId) =>
    tester.widget<KezinCheckbox>(_box(userId)).selection ==
    KezinCheckboxSelection.checked;

void main() {
  late ClientAttendanceLocalizations l10n;

  setUp(() async {
    l10n = await l10nFor(const Locale('en'));
  });

  Future<ClientTestRouter> pump(
    WidgetTester tester,
    ClientViewer viewer, {
    EventTime time = EventTime.running,
    bool cancelled = false,
    Locale locale = const Locale('en'),
    List<FakeAttendee>? attendees,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    seedEventAt(time, cancelled: cancelled, attendees: attendees ?? _people());
    return pumpClientRoutes(
      tester,
      routes: clientAttendanceRoutes,
      path: ClientAttendancePaths.checkOffOf('e-1'),
      locale: locale,
    );
  }

  group('who sees the list', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in const [
        organizer,
        going,
        stranger,
        ClientViewer.guest,
      ]) {
        testWidgets(
          '${viewer.label} ${viewer.userId} in ${locale.languageCode}',
          (tester) async {
            await pump(tester, viewer, locale: locale);
            expectShownWhen(_viewerMatrix, viewer);
            if (viewer.isSignedIn && viewer != organizer) {
              final loc = await l10nFor(locale);
              expect(find.text(loc.checkOffUnavailableTitle), findsOneWidget);
            }
            if (viewer != organizer) {
              expect(find.text('Arman'), findsNothing);
            }
          },
        );
      }
    }
  });

  group('the rows (BRQ-06 R3, R11, AC7, AC14)', () {
    testWidgets('the Organizer is first, ticked and locked', (tester) async {
      await pump(tester, organizer);
      final first = tester.widget<KezinParticipantRow>(
        find.byType(KezinParticipantRow).first,
      );
      expect(first.name, 'Organizer');
      expect(first.caption, l10n.checkOffOrganizer);
      expect(first.attendanceLocked, isTrue);
      expect(first.onAttendedChanged, isNull);
    });

    testWidgets('waitlisted and pending users are not listed', (tester) async {
      await pump(tester, organizer);
      expect(find.text('Waitlisted Zhan'), findsNothing);
      expect(find.text('Pending Asel'), findsNothing);
      expect(find.byType(KezinParticipantRow), findsNWidgets(4));
    });

    testWidgets('ticks mirror the server records', (tester) async {
      await pump(tester, organizer);
      expect(_ticked(tester, 'u-2'), isTrue);
      expect(_ticked(tester, 'u-3'), isTrue);
      expect(_ticked(tester, 'u-4'), isFalse);
    });

    testWidgets('9 participants, none ticked: "Marked 1 of 10" (AC14)', (
      tester,
    ) async {
      await pump(
        tester,
        organizer,
        attendees: [
          for (var i = 0; i < 9; i++)
            FakeAttendee(userId: 'p$i', name: 'Person $i'),
        ],
      );
      expect(find.text(l10n.checkOffMarked(1, 10)), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('every page of a long list is loaded', (tester) async {
      await pump(
        tester,
        organizer,
        attendees: [
          for (var i = 0; i < 120; i++)
            FakeAttendee(userId: 'p$i', name: 'Person $i'),
        ],
      );
      expect(find.text(l10n.checkOffMarked(1, 121)), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(FakeAttendanceRemoteDataSource.rosterOp),
        2,
      );
    });
  });

  group('by time window and status', () {
    for (final time in [EventTime.farBefore, EventTime.soonBefore]) {
      testWidgets('${time.name}: "Not open yet", no list (R3)', (tester) async {
        await pump(tester, organizer, time: time);
        expect(find.text(l10n.checkOffNotOpenTitle), findsOneWidget);
        expect(find.byType(KezinParticipantRow), findsNothing);
        expect(find.text(l10n.checkOffDone), findsNothing);
      });
    }

    for (final time in [EventTime.running, EventTime.afterQr]) {
      testWidgets('${time.name}: editable, counter "Marked", Done offered', (
        tester,
      ) async {
        await pump(tester, organizer, time: time);
        expect(find.text(l10n.checkOffMarked(3, 4)), findsOneWidget);
        expect(find.text(l10n.checkOffDone), findsOneWidget);
        expect(find.text(l10n.checkOffReadOnlyHint), findsNothing);
        expect(
          tester
              .widget<KezinParticipantRow>(
                find.byKey(const ValueKey('u-4')),
              )
              .onAttendedChanged,
          isNotNull,
        );
      });
    }

    testWidgets('after end + 24 h: read-only, "N of M came", no Done (A7)', (
      tester,
    ) async {
      await pump(tester, organizer, time: EventTime.afterDeadline);
      expect(find.text(l10n.checkOffCame(3, 4)), findsOneWidget);
      expect(find.text(l10n.checkOffReadOnlyHint), findsOneWidget);
      expect(find.text(l10n.checkOffDone), findsNothing);
      expect(find.byType(KezinBottomActionBar), findsNothing);
      for (final id in ['u-2', 'u-3', 'u-4']) {
        expect(
          tester
              .widget<KezinParticipantRow>(find.byKey(ValueKey(id)))
              .onAttendedChanged,
          isNull,
        );
      }
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('closed with no participant record: "not recorded" (R6)', (
      tester,
    ) async {
      await pump(
        tester,
        organizer,
        time: EventTime.afterDeadline,
        attendees: [FakeAttendee(userId: 'u-4', name: 'Bota')],
      );
      expect(find.text(l10n.checkOffNotRecorded), findsOneWidget);
    });

    testWidgets('a cancelled event: unavailable (A9)', (tester) async {
      await pump(tester, organizer, cancelled: true);
      expect(find.text(l10n.checkOffUnavailableTitle), findsOneWidget);
      expect(find.byType(KezinParticipantRow), findsNothing);
    });
  });

  group('ticking and saving', () {
    testWidgets('a tick changes the counter and sends nothing yet', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-4'));
      await settleClient(tester);
      expect(_ticked(tester, 'u-4'), isTrue);
      expect(find.text(l10n.checkOffMarked(4, 4)), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeAttendanceRemoteDataSource.checkOffOp,
        ),
        0,
      );
    });

    testWidgets('Done sends the change and shows "N of M came" (AC5)', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-4'));
      await settleClient(tester);
      await tester.tap(find.text(l10n.checkOffDone));
      await settleClient(tester);
      expect(server.lastCheckOff?.mark, ['u-4']);
      expect(server.lastCheckOff?.unmark, isEmpty);
      expect(find.text(l10n.checkOffCame(4, 4)), findsWidgets);
      expect(server.hasRecord('e-1', 'u-4'), isTrue);
    });

    testWidgets('Done with nothing changed sends no request', (tester) async {
      await pump(tester, organizer);
      await tester.tap(find.text(l10n.checkOffDone));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeAttendanceRemoteDataSource.checkOffOp,
        ),
        0,
      );
    });

    testWidgets('unticking a check-off-only record asks nothing (S3)', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-3'));
      await settleClient(tester);
      expect(find.text(l10n.checkOffRemoveQrTitle), findsNothing);
      expect(_ticked(tester, 'u-3'), isFalse);
    });

    testWidgets('unticking a QR record asks first; keep leaves it (AC13)', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-2'));
      await settleClient(tester);
      expect(find.text(l10n.checkOffRemoveQrTitle), findsOneWidget);
      await tester.tap(find.text(l10n.checkOffRemoveQrCancel));
      await settleClient(tester);
      expect(_ticked(tester, 'u-2'), isTrue);
      expect(
        FakeCallControl.instance.calls(
          FakeAttendanceRemoteDataSource.checkOffOp,
        ),
        0,
      );
    });

    testWidgets('confirming removes the QR record only after Done (AC13)', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-2'));
      await settleClient(tester);
      await tester.tap(find.text(l10n.checkOffRemoveQrConfirm));
      await settleClient(tester);
      expect(_ticked(tester, 'u-2'), isFalse);
      expect(server.hasRecord('e-1', 'u-2'), isTrue);
      await tester.tap(find.text(l10n.checkOffDone));
      await settleClient(tester);
      expect(server.lastCheckOff?.unmark, ['u-2']);
      expect(server.lastCheckOff?.confirm, isTrue);
      expect(server.hasRecord('e-1', 'u-2'), isFalse);
    });

    testWidgets('the Organizer row cannot be unticked (R11)', (tester) async {
      await pump(tester, organizer);
      await tester.tap(_box('org-1'));
      await settleClient(tester);
      expect(_ticked(tester, 'org-1'), isTrue);
    });

    testWidgets('a failed save keeps the ticks and offers Retry', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-4'));
      await settleClient(tester);
      FakeCallControl.instance.failNext(
        FakeAttendanceRemoteDataSource.checkOffOp,
      );
      await tester.tap(find.text(l10n.checkOffDone));
      await settleClient(tester);
      expect(_ticked(tester, 'u-4'), isTrue);
      expect(find.text(l10n.checkOffRetry), findsOneWidget);
    });

    testWidgets('the window closes between load and Done: nothing changes', (
      tester,
    ) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-4'));
      await settleClient(tester);
      FakeCallControl.instance.failNext(
        FakeAttendanceRemoteDataSource.checkOffOp,
        statusCode: 409,
        errorCode: 'CHECK_OFF_WINDOW_CLOSED',
      );
      await tester.tap(find.text(l10n.checkOffDone));
      await settleClient(tester);
      expect(server.hasRecord('e-1', 'u-4'), isFalse);
    });
  });

  group('"Done" loads on its button alone', () {
    Future<void> tickOne(WidgetTester tester) async {
      await pump(tester, organizer);
      await tester.tap(_box('u-4'));
      await settleClient(tester);
    }

    testWidgets('success', (tester) async {
      await tickOne(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.checkOffDone),
        operation: FakeAttendanceRemoteDataSource.checkOffOp,
      );
    });

    testWidgets('failure', (tester) async {
      await tickOne(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.checkOffDone),
        operation: FakeAttendanceRemoteDataSource.checkOffOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });
  });

  group('screen states', () {
    Future<void> offline(WidgetTester tester) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      seedEventAt(EventTime.running, attendees: _people());
      FakeCallControl.instance.failNextOffline(
        FakeAttendanceRemoteDataSource.rosterOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.checkOffOf('e-1'),
      );
    }

    testWidgets('offline shows the offline state and no rows', (tester) async {
      await offline(tester);
      expect(find.text(l10n.checkOffOfflineTitle), findsOneWidget);
      expect(find.byType(KezinParticipantRow), findsNothing);
    });

    testWidgets('Retry that succeeds', (tester) async {
      await offline(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.checkOffRetry),
        operation: FakeAttendanceRemoteDataSource.rosterOp,
      );
      expect(find.byType(KezinParticipantRow), findsWidgets);
    });

    testWidgets('Retry that fails again', (tester) async {
      await offline(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.checkOffRetry),
        operation: FakeAttendanceRemoteDataSource.rosterOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinParticipantRow), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('who was there', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      seedEventAt(
        EventTime.running,
        attendees: [
          FakeAttendee(
            userId: 'u-2',
            name: 'Aigerim Nurzhanovna Sadykova-Abdrakhmanova',
            methods: {'qr'},
          ),
          FakeAttendee(userId: 'u-3', name: 'Бекзат Мұратұлы Әбдірахманов'),
          FakeAttendee(userId: 'u-4', name: 'Bota'),
        ],
      );
      await layout.pump(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.checkOffOf('e-1'),
      );
      expect(find.byType(KezinParticipantRow), findsWidgets);
    });
  });
}
