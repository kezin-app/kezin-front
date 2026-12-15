import 'package:client_attendance/gen/l10n/client_attendance_localizations.dart';
import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart'
    as qr;
import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:client_attendance/src/features/check_off/presentation/blocs/check_off/check_off_bloc.dart';
import 'package:client_attendance/src/features/check_off/presentation/screens/check_off_screen.dart';
import 'package:client_attendance/src/features/event_qr/domain/entities/event_qr_view.dart';
import 'package:client_attendance/src/features/event_qr/presentation/blocs/event_qr/event_qr_bloc.dart';
import 'package:client_attendance/src/features/event_qr/presentation/screens/event_qr_screen.dart';
import 'package:client_attendance/src/features/scanner/presentation/blocs/scanner/scanner_bloc.dart';
import 'package:client_attendance/src/features/scanner/presentation/screens/scanner_screen.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../design_system/test/support/package_assets.dart';

class _MockCheckOffBloc extends Mock implements CheckOffBloc {}

class _MockEventQrBloc extends Mock implements EventQrBloc {}

class _MockScannerBloc extends Mock implements ScannerBloc {}

final _opens = DateTime(2030, 6, 12, 21);

final _summary = OrganizerAttendanceSummary(
  markedCount: 1,
  totalCount: 3,
  phase: CheckOffPhase.marking,
  recordingStatus: RecordingStatus.pending,
  checkOffOpensAt: _opens,
  checkOffClosesAt: _opens.add(const Duration(hours: 24)),
);

final _roster = RosterView(
  summary: _summary,
  items: const [
    RosterItem(
      userId: 'u-1',
      displayName: 'Aigerim Sadykova',
      isOrganizer: true,
      attended: true,
      locked: true,
      editable: false,
      methods: {'qr'},
    ),
    RosterItem(
      userId: 'u-2',
      displayName: 'Dauren Nurlanov',
      isOrganizer: false,
      attended: true,
      locked: false,
      editable: true,
      methods: {'qr'},
    ),
    RosterItem(
      userId: 'u-3',
      displayName: 'Madina Akhmetova',
      isOrganizer: false,
      attended: false,
      locked: false,
      editable: true,
      methods: {},
    ),
  ],
);

final _qr = EventQrView(
  code: qr.EventCheckInCode(
    token: 'kezin-event-qr-token',
    validFrom: _opens.subtract(const Duration(hours: 2)),
    validTo: _opens.add(const Duration(hours: 2)),
    state: qr.EventQrState.active,
  ),
  summary: _summary,
);

T _mockBloc<T extends BlocBase<S>, S>(T bloc, S state) {
  when(() => bloc.state).thenReturn(state);
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

void main() {
  usePackageAssets();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: dark ? KezinTheme.dark() : KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientAttendanceLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientAttendanceLocalizations.supportedLocales,
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  // The camera phases need the scanner plugin; the screens a user reads
  // and acts on are the join offer and the results.
  const screens = <String, Widget>{
    'check-off': _CheckOff(),
    'event QR': _EventQr(),
    'scanner join offer': _Scanner(
      ScannerState(phase: ScannerPhase.joinOffer),
    ),
    'scanner checked in': _Scanner(
      ScannerState(phase: ScannerPhase.done, outcome: ScanOutcome.checkedIn),
    ),
    'scanner refused': _Scanner(
      ScannerState(
        phase: ScannerPhase.refused,
        failure: NoConnectionFailure(source: 'test'),
      ),
    ),
  };

  // The event QR refreshes on a timer: unmount it before the test ends.
  Future<void> unmount(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  group('accessibility (NFR-06)', () {
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('$name meets the guidelines ($theme)', (tester) async {
          await pump(tester, screen, dark: dark);

          await expectAccessibilityGuidelines(tester);
          await unmount(tester);
        });
      }

      testWidgets('$name reflows at 200 % text on a phone width', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, screen);
        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }
  });
}

/// The check-off screen over a loaded roster.
class _CheckOff extends StatefulWidget {
  const _CheckOff();

  @override
  State<_CheckOff> createState() => _CheckOffState();
}

class _CheckOffState extends State<_CheckOff> {
  final _bloc = _mockBloc<CheckOffBloc, CheckOffState>(
    _MockCheckOffBloc(),
    CheckOffState(
      status: const StateStatus.success(),
      view: _roster,
      ticked: const {'u-1', 'u-2'},
    ),
  );

  @override
  Widget build(BuildContext context) => BlocProvider<CheckOffBloc>.value(
    value: _bloc,
    child: const CheckOffScreen(eventId: 'e-1'),
  );
}

/// The event QR screen with a loaded code.
class _EventQr extends StatefulWidget {
  const _EventQr();

  @override
  State<_EventQr> createState() => _EventQrState();
}

class _EventQrState extends State<_EventQr> {
  final _bloc = _mockBloc<EventQrBloc, EventQrState>(
    _MockEventQrBloc(),
    EventQrState(status: const StateStatus.success(), view: _qr),
  );

  @override
  Widget build(BuildContext context) => BlocProvider<EventQrBloc>.value(
    value: _bloc,
    child: const EventQrScreen(eventId: 'e-1'),
  );
}

/// The scanner screen in [state].
class _Scanner extends StatefulWidget {
  const _Scanner(this.state);

  final ScannerState state;

  @override
  State<_Scanner> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_Scanner> {
  late final _bloc = _mockBloc<ScannerBloc, ScannerState>(
    _MockScannerBloc(),
    widget.state,
  );

  @override
  Widget build(BuildContext context) => BlocProvider<ScannerBloc>.value(
    value: _bloc,
    child: const ScannerScreen(eventId: 'e-1'),
  );
}
