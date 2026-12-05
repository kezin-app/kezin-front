import 'dart:async';

import 'package:client_attendance/gen/l10n/client_attendance_localizations.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:client_attendance/src/features/check_off/domain/usecases/load_roster_use_case.dart';
import 'package:client_attendance/src/features/check_off/domain/usecases/save_check_off_use_case.dart';
import 'package:client_attendance/src/features/check_off/presentation/blocs/check_off/check_off_bloc.dart';
import 'package:client_attendance/src/features/check_off/presentation/widgets/check_off_load_state.dart';
import 'package:client_attendance/src/features/event_qr/domain/entities/event_qr_view.dart';
import 'package:client_attendance/src/features/event_qr/domain/usecases/get_event_qr_use_case.dart';
import 'package:client_attendance/src/features/event_qr/presentation/blocs/event_qr/event_qr_bloc.dart';
import 'package:client_attendance/src/features/event_qr/presentation/widgets/event_qr_load_state.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/package_assets.dart';

class _MockGetQr extends Mock implements GetEventQrUseCase {}

class _MockLoadRoster extends Mock implements LoadRosterUseCase {}

class _MockSave extends Mock implements SaveCheckOffUseCase {}

const _offline = NoConnectionFailure(source: 'test');
const _unknown = UnknownFailure(source: 'test');

final Finder _loadingButton = find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.loading,
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: KezinTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        ClientAttendanceLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: ClientAttendanceLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

void main() {
  usePackageAssets();

  setUpAll(() => registerFallbackValue(const AttendanceEventParams('x')));

  group('EventQrBloc retry', () {
    test('keeps the error with Retry loading until the answer', () async {
      final get = _MockGetQr();
      when(() => get(any())).thenAnswer((_) async => const Left(_offline));
      final bloc = EventQrBloc('e-1', get)..add(const EventQrEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((state) => state.status.isError);
      expect(bloc.state.retrying, isFalse);

      final reload = Completer<Either<Failure, EventQrView>>();
      when(() => get(any())).thenAnswer((_) => reload.future);
      bloc.add(const EventQrEvent.retried());
      await bloc.stream.firstWhere((state) => state.retrying);
      expect(bloc.state.status, const StateStatus.error(_offline));

      reload.complete(const Left(_unknown));
      await bloc.stream.firstWhere((state) => !state.retrying);
      expect(bloc.state.status, const StateStatus.error(_unknown));
    });

    test('the first load shows the loader', () async {
      final get = _MockGetQr();
      final answer = Completer<Either<Failure, EventQrView>>();
      when(() => get(any())).thenAnswer((_) => answer.future);
      final bloc = EventQrBloc('e-1', get)..add(const EventQrEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.first;

      expect(bloc.state.status.isLoading, isTrue);
      expect(bloc.state.retrying, isFalse);
      answer.complete(const Left(_offline));
    });
  });

  group('CheckOffBloc retry', () {
    test('keeps the error with Retry loading until the answer', () async {
      final load = _MockLoadRoster();
      when(() => load(any())).thenAnswer((_) async => const Left(_offline));
      final bloc = CheckOffBloc('e-1', load, _MockSave())
        ..add(const CheckOffEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((state) => state.status.isError);

      final reload = Completer<Either<Failure, RosterView>>();
      when(() => load(any())).thenAnswer((_) => reload.future);
      bloc.add(const CheckOffEvent.retried());
      await bloc.stream.firstWhere((state) => state.retrying);
      expect(bloc.state.status, const StateStatus.error(_offline));

      reload.complete(const Left(_unknown));
      await bloc.stream.firstWhere((state) => !state.retrying);
      expect(bloc.state.status, const StateStatus.error(_unknown));
    });
  });

  group('load states', () {
    testWidgets('the QR error stays with Retry loading while it retries', (
      tester,
    ) async {
      await _pump(
        tester,
        EventQrLoadState(
          failure: _offline,
          retrying: true,
          onRetry: () {},
          onBack: () {},
        ),
      );

      expect(find.text('No connection'), findsOneWidget);
      expect(_loadingButton, findsOneWidget);
    });

    testWidgets('the check-off error stays with Retry loading while it '
        'retries', (tester) async {
      await _pump(
        tester,
        CheckOffLoadState(
          failure: _offline,
          retrying: true,
          onRetry: () {},
          onBack: () {},
        ),
      );

      expect(find.text('No connection'), findsOneWidget);
      expect(_loadingButton, findsOneWidget);
    });

    testWidgets('without a retry the Retry button is not loading', (
      tester,
    ) async {
      await _pump(
        tester,
        CheckOffLoadState(failure: _offline, onRetry: () {}, onBack: () {}),
      );

      expect(find.text('Try again'), findsOneWidget);
      expect(_loadingButton, findsNothing);
    });
  });
}
