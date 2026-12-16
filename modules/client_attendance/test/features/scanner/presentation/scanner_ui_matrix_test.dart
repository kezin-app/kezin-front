import 'package:client_attendance/client_attendance.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../support/attendance_test_helpers.dart';

const _unverifiedPhone = ClientViewer.signedIn(
  userId: 'stranger-1',
  phoneVerified: false,
);
const _noRiskAck = ClientViewer.signedIn(
  userId: 'stranger-1',
  participantRiskAcknowledged: false,
);

typedef _Texts = ClientAttendanceLocalizations;

void main() {
  late _Texts l10n;
  late FakeScannerCamera camera;

  setUp(() async {
    l10n = await l10nFor(const Locale('en'));
  });

  Future<ClientTestRouter> pump(
    WidgetTester tester,
    ClientViewer viewer, {
    EventTime time = EventTime.running,
    bool cancelled = false,
    FakeJoinMode joinMode = FakeJoinMode.open,
    int capacity = 50,
    List<FakeAttendee>? attendees,
    bool permission = true,
    Locale locale = const Locale('en'),
    bool otherEvent = false,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    camera = FakeScannerCamera()
      ..permissionGranted = permission
      ..install();
    seedEventAt(
      time,
      cancelled: cancelled,
      joinMode: joinMode,
      capacity: capacity,
      attendees: attendees ?? [FakeAttendee(userId: 'me-1', name: 'Me going')],
    );
    if (otherEvent) seedEventAt(time, id: 'e-2', attendees: []);
    final shell = await pumpClientRoutes(
      tester,
      routes: clientAttendanceRoutes,
      path: ClientAttendancePaths.scannerOf('e-1'),
      locale: locale,
    );
    await settleClient(tester);
    return shell;
  }

  Future<void> scan(WidgetTester tester, String token) async {
    camera.emit(token);
    await settleClient(tester);
  }

  String token([String id = 'e-1']) => 'qr-token:$id';

  group('the viewfinder', () {
    testWidgets('shows the camera frame with the hint', (tester) async {
      await pump(tester, going);
      expect(find.byType(KezinQrScannerFrame), findsOneWidget);
      expect(find.text(l10n.scannerHint), findsOneWidget);
      expect(camera.starts, 1);
    });

    testWidgets('camera denied: explanation, settings link, back (A4)', (
      tester,
    ) async {
      await pump(tester, going, permission: false);
      expect(find.text(l10n.scannerPermissionTitle), findsOneWidget);
      expect(find.text(l10n.scannerPermissionDescription), findsOneWidget);
      expect(find.text(l10n.scannerOpenSettings), findsOneWidget);
      expect(find.text(l10n.scannerBack), findsOneWidget);
      expect(find.text(l10n.scannerHint), findsNothing);
      final settings = FakeAppSettings()..install();
      await tester.tap(find.text(l10n.scannerOpenSettings));
      await settleClient(tester);
      expect(settings.opened, 1);
    });
  });

  group('a participant scans (BRQ-06 S1, A1, A3, A6)', () {
    testWidgets('inside the window: marked present, one record (AC1)', (
      tester,
    ) async {
      await pump(tester, going);
      await scan(tester, token());
      expect(find.text(l10n.scannerDoneTitle), findsOneWidget);
      expect(server.hasRecord('e-1', 'me-1'), isTrue);
      expect(find.text(l10n.scannerDone), findsOneWidget);
    });

    testWidgets('a second scan: already recorded, no duplicate (A3)', (
      tester,
    ) async {
      await pump(
        tester,
        going,
        attendees: [
          FakeAttendee(userId: 'me-1', name: 'Me', methods: {'qr'}),
        ],
      );
      await scan(tester, token());
      expect(find.text(l10n.scannerAlreadyTitle), findsOneWidget);
      expect(
        server.event('e-1').attendees.single.methods,
        {'qr'},
      );
    });

    testWidgets('a person ticked by the Organizer gets both methods (AC3)', (
      tester,
    ) async {
      await pump(
        tester,
        going,
        attendees: [
          FakeAttendee(userId: 'me-1', name: 'Me', methods: {'checkoff'}),
        ],
      );
      await scan(tester, token());
      expect(find.text(l10n.scannerDoneTitle), findsOneWidget);
      expect(server.event('e-1').attendees.single.methods, {'checkoff', 'qr'});
    });

    for (final (time, title) in [
      (EventTime.farBefore, 'notYetValid'),
      (EventTime.afterQr, 'expired'),
      (EventTime.afterDeadline, 'expired'),
    ]) {
      testWidgets('${time.name}: refused with the window shown (A1, AC2)', (
        tester,
      ) async {
        await pump(tester, going, time: time);
        await scan(tester, token());
        expect(
          find.text(
            title == 'expired'
                ? l10n.scannerExpiredTitle
                : l10n.scannerNotYetValidTitle,
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.scannerWindowDescription), findsOneWidget);
        expect(server.hasRecord('e-1', 'me-1'), isFalse);
        expect(find.text(l10n.scannerScanAgain), findsOneWidget);
        expect(find.text(l10n.scannerBack), findsOneWidget);
      });
    }

    testWidgets('a code of another event is refused (A6)', (tester) async {
      await pump(tester, going, otherEvent: true);
      await scan(tester, token('e-2'));
      expect(find.text(l10n.scannerOtherEventTitle), findsOneWidget);
      expect(server.hasRecord('e-1', 'me-1'), isFalse);
    });

    testWidgets('a code that is not an event code is refused', (tester) async {
      await pump(tester, going);
      await scan(tester, 'https://example.com');
      expect(find.text(l10n.scannerInvalidTitle), findsOneWidget);
    });

    testWidgets('a cancelled event: nothing is recorded (A9)', (tester) async {
      await pump(tester, going, cancelled: true);
      await scan(tester, token());
      expect(find.text(l10n.scannerUnavailableTitle), findsOneWidget);
      expect(server.hasRecord('e-1', 'me-1'), isFalse);
    });

    testWidgets('"Scan again" returns to the viewfinder', (tester) async {
      await pump(tester, going);
      await scan(tester, 'junk');
      await tester.tap(find.text(l10n.scannerScanAgain));
      await settleClient(tester);
      expect(find.byType(KezinQrScannerFrame), findsOneWidget);
      await scan(tester, token());
      expect(find.text(l10n.scannerDoneTitle), findsOneWidget);
    });

    testWidgets('the Organizer cannot scan: recorded automatically', (
      tester,
    ) async {
      await pump(tester, organizer);
      await scan(tester, token());
      expect(find.text(l10n.scannerOrganizerTitle), findsOneWidget);
    });

    testWidgets('offline: queued, never an error (A5)', (tester) async {
      await pump(tester, going);
      FakeCallControl.instance.failNextOffline(
        FakeAttendanceRemoteDataSource.scanOp,
      );
      await scan(tester, token());
      expect(find.text(l10n.scannerQueuedTitle), findsOneWidget);
      expect(server.hasRecord('e-1', 'me-1'), isFalse);
    });

    testWidgets('a server error shows the error state with Scan again', (
      tester,
    ) async {
      await pump(tester, going);
      FakeCallControl.instance.failNext(FakeAttendanceRemoteDataSource.scanOp);
      await scan(tester, token());
      expect(find.text(l10n.scannerErrorTitle), findsOneWidget);
      expect(find.text(l10n.scannerScanAgain), findsOneWidget);
    });

    testWidgets(
      'while a code is sent: checking state, a second read is dropped',
      (
        tester,
      ) async {
        await pump(tester, going);
        FakeCallControl.instance.hold(FakeAttendanceRemoteDataSource.scanOp);
        camera.emit(token());
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text(l10n.scannerChecking), findsOneWidget);
        camera
          ..emit(token())
          ..emit(token());
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          FakeCallControl.instance.calls(FakeAttendanceRemoteDataSource.scanOp),
          1,
        );
        FakeCallControl.instance.release(FakeAttendanceRemoteDataSource.scanOp);
        await settleClient(tester);
        expect(find.text(l10n.scannerDoneTitle), findsOneWidget);
      },
    );
  });

  group('a user who is not a participant (A2, AC12)', () {
    testWidgets('Open event before the start, free seat: join is offered', (
      tester,
    ) async {
      await pump(tester, stranger, time: EventTime.soonBefore);
      await scan(tester, token());
      expect(find.text(l10n.scannerJoinOfferTitle), findsOneWidget);
      expect(find.text(l10n.scannerJoinAndCheckIn), findsOneWidget);
      expect(find.text(l10n.scannerCancel), findsOneWidget);
      // The first scan creates nothing.
      expect(
        server.event('e-1').attendees.any((a) => a.userId == 'stranger-1'),
        isFalse,
      );
    });

    final refusals =
        <
          String,
          ({
            EventTime time,
            FakeJoinMode mode,
            int capacity,
            String Function(_Texts) text,
          })
        >{
          'the event started': (
            time: EventTime.running,
            mode: FakeJoinMode.open,
            capacity: 50,
            text: (l) => l.scannerJoinStartedDescription,
          ),
          'an Approval event': (
            time: EventTime.soonBefore,
            mode: FakeJoinMode.approval,
            capacity: 50,
            text: (l) => l.scannerJoinApprovalDescription,
          ),
          'a private-link event': (
            time: EventTime.soonBefore,
            mode: FakeJoinMode.privateLink,
            capacity: 50,
            text: (l) => l.scannerJoinApprovalDescription,
          ),
          'the event is full': (
            time: EventTime.soonBefore,
            mode: FakeJoinMode.open,
            capacity: 1,
            text: (l) => l.scannerJoinFullDescription,
          ),
        };
    for (final entry in refusals.entries) {
      testWidgets('${entry.key}: refused with the reason, nothing created', (
        tester,
      ) async {
        await pump(
          tester,
          stranger,
          time: entry.value.time,
          joinMode: entry.value.mode,
          capacity: entry.value.capacity,
        );
        await scan(tester, token());
        expect(find.text(l10n.scannerNotJoinableTitle), findsOneWidget);
        expect(find.text(entry.value.text(l10n)), findsOneWidget);
        expect(find.text(l10n.scannerJoinAndCheckIn), findsNothing);
        expect(
          server.event('e-1').attendees.any((a) => a.userId == 'stranger-1'),
          isFalse,
        );
      });
    }

    testWidgets('a waitlisted user is a non-participant too', (tester) async {
      await pump(
        tester,
        stranger,
        time: EventTime.soonBefore,
        joinMode: FakeJoinMode.approval,
        attendees: [
          FakeAttendee(
            userId: 'stranger-1',
            name: 'Me',
            membership: FakeMembership.waitlisted,
          ),
        ],
      );
      await scan(tester, token());
      expect(find.text(l10n.scannerNotJoinableTitle), findsOneWidget);
      expect(server.hasRecord('e-1', 'stranger-1'), isFalse);
    });

    testWidgets('a guest reaching the path records nothing', (tester) async {
      await pump(tester, ClientViewer.guest);
      await scan(tester, token());
      expect(find.text(l10n.scannerDoneTitle), findsNothing);
      expect(find.text(l10n.scannerJoinAndCheckIn), findsNothing);
      expect(
        server.event('e-1').attendees.every((a) => a.methods.isEmpty),
        isTrue,
      );
    });
  });

  group('join and check in (BRQ-06 A2, BRQ-05 A13)', () {
    Future<ClientTestRouter> offer(
      WidgetTester tester, {
      ClientViewer viewer = stranger,
    }) async {
      final shell = await pump(tester, viewer, time: EventTime.soonBefore);
      await scan(tester, token());
      return shell;
    }

    testWidgets('joins and records together', (tester) async {
      await offer(tester);
      await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
      await settleClient(tester);
      expect(find.text(l10n.scannerJoinedTitle), findsOneWidget);
      expect(server.hasRecord('e-1', 'stranger-1'), isTrue);
      expect(server.scans.last.join, isTrue);
    });

    testWidgets('Cancel returns to the viewfinder, nothing created', (
      tester,
    ) async {
      await offer(tester);
      await tester.tap(find.text(l10n.scannerCancel));
      await settleClient(tester);
      expect(find.byType(KezinQrScannerFrame), findsOneWidget);
      expect(server.hasRecord('e-1', 'stranger-1'), isFalse);
    });

    testWidgets('the phone check runs first; backing out sends nothing', (
      tester,
    ) async {
      final shell = await offer(tester, viewer: _unverifiedPhone);
      shell.phoneVerificationAnswer = false;
      await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
      await settleClient(tester);
      expect(shell.phoneVerificationPrompts, greaterThan(0));
      expect(find.text(l10n.scannerJoinOfferTitle), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(FakeAttendanceRemoteDataSource.scanOp),
        1,
      );
    });

    testWidgets(
      'the risk acknowledgment runs first; backing out sends nothing',
      (
        tester,
      ) async {
        final shell = await offer(tester, viewer: _noRiskAck);
        shell.riskAcknowledgmentAnswer = false;
        await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
        await settleClient(tester);
        expect(shell.riskAcknowledgmentPrompts, isNotEmpty);
        expect(find.text(l10n.scannerJoinOfferTitle), findsOneWidget);
        expect(
          FakeCallControl.instance.calls(FakeAttendanceRemoteDataSource.scanOp),
          1,
        );
      },
    );

    testWidgets('after the checks pass the join goes through', (tester) async {
      final shell = await offer(tester, viewer: _noRiskAck);
      await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
      await settleClient(tester);
      expect(shell.riskAcknowledgmentPrompts, isNotEmpty);
      expect(find.text(l10n.scannerJoinedTitle), findsOneWidget);
    });

    testWidgets('the seat is gone at confirm: refused as full, never queued', (
      tester,
    ) async {
      await offer(tester);
      FakeCallControl.instance.failNext(
        FakeAttendanceRemoteDataSource.scanOp,
        statusCode: 409,
        errorCode: 'EVENT_FULL',
      );
      await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
      await settleClient(tester);
      expect(find.text(l10n.scannerJoinFullDescription), findsOneWidget);
    });

    testWidgets('a private event without an invitation says so (A13)', (
      tester,
    ) async {
      await offer(tester);
      FakeCallControl.instance.failNext(
        FakeAttendanceRemoteDataSource.scanOp,
        statusCode: 403,
        errorCode: 'PRIVATE_EVENT_JOIN_RIGHT_REQUIRED',
      );
      await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
      await settleClient(tester);
      expect(find.text(l10n.scannerNotJoinableTitle), findsOneWidget);
      expect(
        find.text(l10n.scannerJoinInvitationDescription),
        findsOneWidget,
      );
    });

    testWidgets('no connection on confirm: error with Scan again, not queued', (
      tester,
    ) async {
      await offer(tester);
      FakeCallControl.instance.failNextOffline(
        FakeAttendanceRemoteDataSource.scanOp,
      );
      await tester.tap(find.text(l10n.scannerJoinAndCheckIn));
      await settleClient(tester);
      expect(find.text(l10n.scannerQueuedTitle), findsNothing);
      expect(find.text(l10n.scannerScanAgain), findsOneWidget);
    });

    testWidgets('"Join and check in" loads on its button alone: success', (
      tester,
    ) async {
      await offer(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.scannerJoinAndCheckIn),
        operation: FakeAttendanceRemoteDataSource.scanOp,
      );
    });

    testWidgets('"Join and check in" loads on its button alone: failure', (
      tester,
    ) async {
      await offer(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.scannerJoinAndCheckIn),
        operation: FakeAttendanceRemoteDataSource.scanOp,
        failWith: (statusCode: 409, errorCode: 'EVENT_FULL'),
      );
    });
  });

  group('who sees what, in ru too', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('result texts in ${locale.languageCode}', (tester) async {
        await pump(tester, going, locale: locale);
        final loc = await l10nFor(locale);
        await scan(tester, token());
        expect(find.text(loc.scannerDoneTitle), findsOneWidget);
        expect(find.textContaining('проверено'), findsNothing);
        expect(find.textContaining('безопасно'), findsNothing);
        expect(find.textContaining('checked'), findsNothing);
      });
    }
  });

  group('layout', () {
    testClientLayouts('scanner result', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: going);
      addTearDown(env.dispose);
      camera = FakeScannerCamera()..install();
      seedEventAt(
        EventTime.farBefore,
        attendees: [FakeAttendee(userId: 'me-1', name: 'Me')],
      );
      await layout.pump(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.scannerOf('e-1'),
      );
      await settleClient(tester);
      camera.emit(token());
      await settleClient(tester);
      expect(find.byType(KezinAnswerPage), findsOneWidget);
    });

    testClientLayouts('scanner camera denied', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: going);
      addTearDown(env.dispose);
      camera = FakeScannerCamera()
        ..permissionGranted = false
        ..install();
      seedEventAt(EventTime.running);
      await layout.pump(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.scannerOf('e-1'),
      );
      await settleClient(tester);
      expect(find.byType(KezinAnswerPage), findsOneWidget);
    });
  });
}
