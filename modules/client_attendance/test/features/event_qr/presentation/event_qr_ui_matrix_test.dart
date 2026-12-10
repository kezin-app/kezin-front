import 'package:client_attendance/client_attendance.dart';
import 'package:client_attendance/src/common/presentation/helpers/almaty_time.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/attendance_test_helpers.dart';

/// Who may open the QR (BRQ-06 S1 step 1, 4.2 "Organizer: show QR"): the
/// Organizer of the event only; the server refuses everybody else.
final _viewerMatrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the code',
    brq: 'BRQ-06 S1 step 1, 4.2',
    when: {organizer},
    finder: () => find.byType(KezinEventQrCode),
  ),
  ShownWhen(
    'the counter «Marked N of M»',
    brq: 'BRQ-06 S1 step 3, R11',
    when: {organizer},
    finder: () => find.byType(KezinAttendanceSummary),
  ),
  ShownWhen(
    'the "Mark manually" action',
    brq: 'BRQ-06 S2, A4',
    when: {organizer},
    finder: () => find.byType(KezinBottomActionBar),
  ),
];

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
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    FakeScreenBrightness().install();
    seedEventAt(
      time,
      cancelled: cancelled,
      attendees: [
        FakeAttendee(userId: 'me-1', name: 'Dana', methods: {'qr'}),
        FakeAttendee(userId: 'u-2', name: 'Arman'),
      ],
    );
    return pumpClientRoutes(
      tester,
      routes: clientAttendanceRoutes,
      path: ClientAttendancePaths.eventQrOf('e-1'),
      locale: locale,
    );
  }

  group('who sees the code', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in const [
        organizer,
        going,
        stranger,
        ClientViewer.guest,
      ]) {
        testWidgets(
          '${viewer.label} ${viewer.userId} in ${locale.languageCode}',
          (
            tester,
          ) async {
            await pump(tester, viewer, locale: locale);
            expectShownWhen(_viewerMatrix, viewer);
            if (viewer.isSignedIn && viewer != organizer) {
              final loc = await l10nFor(locale);
              expect(find.text(loc.eventQrUnavailableTitle), findsOneWidget);
            }
            if (viewer != organizer) {
              // A guest is kept out by the router guard (tested in the app);
              // reaching the path anyway never shows the code.
              expect(find.byType(KezinEventQrCode), findsNothing);
              expect(find.byType(KezinAttendanceSummary), findsNothing);
            }
          },
        );
      }
    }
  });

  group('the counter (Organizer included, never a percent)', () {
    testWidgets('1 organizer + 2 participants, 1 marked: 2 of 3', (
      tester,
    ) async {
      await pump(tester, organizer);
      expect(find.text(l10n.eventQrMarked(2, 3)), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
    });
  });

  group('the code by time window', () {
    final cases =
        <
          EventTime,
          ({bool active, String Function(ClientAttendanceLocalizations) hint})
        >{
          EventTime.farBefore: (
            active: false,
            hint: (l) => l.eventQrNotYetValid,
          ),
          EventTime.soonBefore: (active: true, hint: (l) => l.eventQrHint),
          EventTime.running: (active: true, hint: (l) => l.eventQrHint),
          EventTime.afterQr: (active: false, hint: (l) => l.eventQrExpired),
          EventTime.afterDeadline: (
            active: false,
            hint: (l) => l.eventQrExpired,
          ),
        };
    for (final entry in cases.entries) {
      testWidgets(
        '${entry.key.name}: ${entry.value.active ? 'active' : 'inactive'}',
        (
          tester,
        ) async {
          await pump(tester, organizer, time: entry.key);
          final code = tester.widget<KezinEventQrCode>(
            find.byType(KezinEventQrCode),
          );
          expect(
            code.state,
            entry.value.active
                ? KezinQrCodeState.active
                : KezinQrCodeState.inactive,
          );
          expect(find.text(entry.value.hint(l10n)), findsOneWidget);
          // The window is always explained (S1, R2) with the Almaty times.
          final event = server.event('e-1');
          expect(
            find.text(
              l10n.eventQrWindow(
                almatyTime(event.qrFrom),
                almatyTime(event.qrTo),
              ),
            ),
            findsOneWidget,
          );
        },
      );
    }

    testWidgets('a cancelled event offers no code (A9)', (tester) async {
      await pump(tester, organizer, cancelled: true);
      expect(find.byType(KezinEventQrCode), findsNothing);
      expect(find.text(l10n.eventQrUnavailableTitle), findsOneWidget);
    });
  });

  group('brightness', () {
    testWidgets('is raised while the code is open and given back', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      final brightness = FakeScreenBrightness()..install();
      seedEventAt(EventTime.running);
      await pumpClientRoutes(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.eventQrOf('e-1'),
      );
      expect(brightness.set, [1.0]);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(brightness.resets, 1);
    });

    testWidgets('a platform that refuses the change still shows the code', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      FakeScreenBrightness().install();
      (FakeScreenBrightness()..refuse = true).install();
      seedEventAt(EventTime.running);
      await pumpClientRoutes(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.eventQrOf('e-1'),
      );
      expect(find.byType(KezinEventQrCode), findsOneWidget);
    });
  });

  group('refresh while open (every 10 s)', () {
    testWidgets('the counter follows the server', (tester) async {
      await pump(tester, organizer);
      expect(find.text(l10n.eventQrMarked(2, 3)), findsOneWidget);
      server.event('e-1').attendees.last.methods.add('checkoff');
      await pumpFor(tester, const Duration(seconds: 11));
      expect(find.text(l10n.eventQrMarked(3, 3)), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(FakeAttendanceRemoteDataSource.qrOp),
        greaterThan(1),
      );
    });

    testWidgets('a failed refresh keeps the code and the counter', (
      tester,
    ) async {
      await pump(tester, organizer);
      FakeCallControl.instance.failNextOffline(
        FakeAttendanceRemoteDataSource.qrOp,
      );
      await pumpFor(tester, const Duration(seconds: 11));
      expect(find.byType(KezinEventQrCode), findsOneWidget);
      expect(find.text(l10n.eventQrMarked(2, 3)), findsOneWidget);
    });

    testWidgets('the code state follows the clock (active to expired)', (
      tester,
    ) async {
      await pump(tester, organizer);
      sl<ClientViewerSession>().now = () =>
          DateTime.now().add(const Duration(hours: 10));
      await pumpFor(tester, const Duration(seconds: 11));
      final code = tester.widget<KezinEventQrCode>(
        find.byType(KezinEventQrCode),
      );
      expect(code.state, KezinQrCodeState.inactive);
      expect(find.text(l10n.eventQrExpired), findsOneWidget);
    });
  });

  group('screen states', () {
    testWidgets('offline shows Retry and no code', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      FakeScreenBrightness().install();
      seedEventAt(EventTime.running);
      FakeCallControl.instance.failNextOffline(
        FakeAttendanceRemoteDataSource.qrOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.eventQrOf('e-1'),
      );
      expect(find.text(l10n.eventQrOfflineTitle), findsOneWidget);
      expect(find.byType(KezinEventQrCode), findsNothing);
    });

    testWidgets('a counter that cannot be read leaves the code alone', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      FakeScreenBrightness().install();
      seedEventAt(EventTime.running);
      FakeCallControl.instance.failNext(
        FakeAttendanceRemoteDataSource.summaryOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.eventQrOf('e-1'),
      );
      expect(find.byType(KezinEventQrCode), findsOneWidget);
      expect(find.text(l10n.eventQrMarked(1, 1)), findsNothing);
    });

    testWidgets('"Mark manually" opens the check-off screen', (tester) async {
      final shell = await pump(tester, organizer);
      await tester.tap(find.text(l10n.eventQrMarkManually));
      await settleClient(tester);
      expect(
        shell.pushedPaths,
        contains(ClientAttendancePaths.checkOffOf('e-1')),
      );
    });
  });

  group('loading shows on the Retry button alone', () {
    Future<void> offlineThenRetry(WidgetTester tester) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      FakeScreenBrightness().install();
      seedEventAt(EventTime.running);
      FakeCallControl.instance.failNextOffline(
        FakeAttendanceRemoteDataSource.qrOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.eventQrOf('e-1'),
      );
    }

    testWidgets('a retry that succeeds', (tester) async {
      await offlineThenRetry(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventQrRetry),
        operation: FakeAttendanceRemoteDataSource.qrOp,
      );
      expect(find.byType(KezinEventQrCode), findsOneWidget);
    });

    testWidgets('a retry that fails again', (tester) async {
      await offlineThenRetry(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventQrRetry),
        operation: FakeAttendanceRemoteDataSource.qrOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinEventQrCode), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('event QR', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      FakeScreenBrightness().install();
      seedEventAt(EventTime.running);
      await layout.pump(
        tester,
        routes: clientAttendanceRoutes,
        path: ClientAttendancePaths.eventQrOf('e-1'),
      );
      expect(find.byType(KezinEventQrCode), findsOneWidget);
    });
  });
}
