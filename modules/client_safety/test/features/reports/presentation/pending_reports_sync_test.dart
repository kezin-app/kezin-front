import 'dart:async';

import 'package:client_safety/client_safety.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/usecases/flush_pending_reports_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockFlush extends Mock implements FlushPendingReportsUseCase {}

/// The queue of reports made without a network is sent when the network is
/// back (BRQ-11 S1, A5; Story 111.1): at start, every minute and when the app
/// returns to the foreground, only for a signed-in user, one run at a time,
/// and a failing run leaves the queue for the next one. Each received case
/// number shows in a snackbar above the page the user is on.

ReportReceipt _receipt(String number) => ReportReceipt(
  caseId: 'c-$number',
  caseNumber: number,
  dueAt: DateTime(2026, 12, 22),
  isExisting: false,
);

Future<Either<Failure, List<ReportReceipt>>> _answer(List<String> numbers) =>
    Future.value(Right([for (final number in numbers) _receipt(number)]));

/// A widget test that unmounts the sync before the framework checks that no
/// timer is pending, and leaves the container as it found it.
void scenario(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  try {
    await body(tester);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    if (sl.isRegistered<FlushPendingReportsUseCase>()) {
      await sl.unregister<FlushPendingReportsUseCase>();
    }
  }
});

void main() {
  late _MockFlush flush;
  late int flushes;
  late Future<Either<Failure, List<ReportReceipt>>> Function() nextAnswer;
  final navigatorKey = GlobalKey<NavigatorState>();

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    flush = _MockFlush();
    flushes = 0;
    nextAnswer = () => _answer(const []);
    when(() => flush(any())).thenAnswer((_) {
      flushes++;
      return nextAnswer();
    });
    sl.registerSingleton<FlushPendingReportsUseCase>(flush);
  });

  tearDown(() async {
    if (sl.isRegistered<FlushPendingReportsUseCase>()) {
      await sl.unregister<FlushPendingReportsUseCase>();
    }
  });

  /// The sync in the `MaterialApp` builder, the way the client app places it.
  Future<void> pumpSync(WidgetTester tester, {bool signedIn = true}) =>
      tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
            ClientSafetyLocalizations.delegate,
          ],
          supportedLocales: ClientSafetyLocalizations.supportedLocales,
          builder: (context, child) => PendingReportsSync(
            signedIn: signedIn,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const Scaffold(body: Text('home')),
        ),
      );

  Future<void> resume(WidgetTester tester) async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  }

  Finder caseText(String number) =>
      find.text('Your report was received. Case $number.');

  scenario('a signed-in user: the queue is sent at the start and the case '
      'number is announced', (tester) async {
    nextAnswer = () => _answer(['R-101']);

    await pumpSync(tester);
    await tester.pump();

    expect(flushes, 1);
    expect(caseText('R-101'), findsOneWidget);
  });

  scenario('several case numbers: one snackbar for each, the last stays', (
    tester,
  ) async {
    nextAnswer = () => _answer(['R-101', 'R-102']);

    await pumpSync(tester);
    await tester.pump();

    expect(flushes, 1);
    expect(caseText('R-102'), findsOneWidget);
  });

  scenario('an empty queue announces nothing', (tester) async {
    await pumpSync(tester);
    await tester.pump();

    expect(flushes, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  scenario('a failed flush announces nothing', (tester) async {
    nextAnswer = () => Future.value(
      const Left<Failure, List<ReportReceipt>>(
        NoConnectionFailure(source: 'test'),
      ),
    );

    await pumpSync(tester);
    await tester.pump();

    expect(flushes, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  scenario('a guest sends nothing, at the start, every minute or on '
      'return', (tester) async {
    await pumpSync(tester, signedIn: false);
    await tester.pump(const Duration(minutes: 3));
    await resume(tester);

    expect(flushes, 0);
  });

  scenario('it runs again every minute', (tester) async {
    await pumpSync(tester);
    await tester.pump();
    expect(flushes, 1);

    await tester.pump(const Duration(minutes: 1));
    expect(flushes, 2);
    await tester.pump(const Duration(minutes: 1));
    expect(flushes, 3);
  });

  scenario('it runs when the app returns to the foreground', (tester) async {
    await pumpSync(tester);
    await tester.pump();

    await resume(tester);

    expect(flushes, 2);
  });

  scenario('a user who signs in later is served at the next run, not at '
      'the sign-in', (tester) async {
    await pumpSync(tester, signedIn: false);
    await tester.pump(const Duration(seconds: 30));
    expect(flushes, 0);

    await pumpSync(tester);
    await tester.pump();
    expect(flushes, 0, reason: 'a sign-in alone starts no run');

    await tester.pump(const Duration(seconds: 30));

    expect(flushes, 1);
  });

  scenario('a run that is still sending blocks the next one', (tester) async {
    final gate = Completer<Either<Failure, List<ReportReceipt>>>();
    nextAnswer = () => gate.future;
    await pumpSync(tester);
    await tester.pump();
    expect(flushes, 1);

    await tester.pump(const Duration(minutes: 1));
    await resume(tester);
    expect(flushes, 1, reason: 'one run at a time');

    gate.complete(Right([_receipt('R-7')]));
    await tester.pump();
    await tester.pump();
    expect(caseText('R-7'), findsOneWidget);

    nextAnswer = () => _answer(const []);
    await tester.pump(const Duration(minutes: 1));
    expect(flushes, 2);
  });

  scenario('a failing run is swallowed and the next one tries again', (
    tester,
  ) async {
    var calls = 0;
    nextAnswer = () {
      calls++;
      if (calls == 1) throw StateError('offline');
      return _answer(['R-9']);
    };
    await pumpSync(tester);
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(minutes: 1));
    expect(caseText('R-9'), findsOneWidget);
  });

  scenario('after dispose nothing runs', (tester) async {
    await pumpSync(tester);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pump(const Duration(minutes: 3));
    await resume(tester);

    expect(flushes, 1);
  });

  scenario('without the use case in the container it does nothing', (
    tester,
  ) async {
    await sl.unregister<FlushPendingReportsUseCase>();

    await pumpSync(tester);
    await tester.pump(const Duration(minutes: 2));
    await resume(tester);

    expect(flushes, 0);
    expect(find.text('home'), findsOneWidget);
  });

  scenario('the snackbar shows above the page the user is on', (
    tester,
  ) async {
    await pumpSync(tester);
    await tester.pump();
    navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('page above')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('page above'), findsOneWidget);

    nextAnswer = () => _answer(['R-55']);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 300));

    expect(caseText('R-55'), findsOneWidget);
    expect(find.text('page above'), findsOneWidget);
  });
}
