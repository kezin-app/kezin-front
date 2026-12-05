import 'dart:async';

import 'package:client_safety/gen/l10n/client_safety_localizations.dart';
import 'package:client_safety/src/common/presentation/widgets/safety_load_state.dart';
import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:client_safety/src/features/blocks/domain/usecases/list_blocked_users_use_case.dart';
import 'package:client_safety/src/features/blocks/domain/usecases/unblock_user_use_case.dart';
import 'package:client_safety/src/features/blocks/presentation/blocs/blocked_users/blocked_users_bloc.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/get_report_case_use_case.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_case/report_case_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_form_load_state.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockGetCase extends Mock implements GetReportCaseUseCase {}

class _MockList extends Mock implements ListBlockedUsersUseCase {}

class _MockUnblock extends Mock implements UnblockUserUseCase {}

class _MockReportCase extends Mock implements ReportCase {}

const _failure = NoConnectionFailure(source: 'test');
const _timeout = TimeoutFailure(source: 'test');

void main() {
  setUpAll(() => registerFallbackValue(const NoParams()));

  group('ReportCaseBloc retry', () {
    late _MockGetCase get;
    late ReportCaseBloc bloc;

    setUp(() {
      get = _MockGetCase();
      bloc = ReportCaseBloc('case-1', get);
    });

    tearDown(() => bloc.close());

    test('a retry keeps the error until it answers', () async {
      when(() => get(any())).thenAnswer((_) async => const Left(_failure));
      bloc.add(const ReportCaseEvent.started());
      await pumpEventQueue();

      final retry = Completer<Either<Failure, ReportCase>>();
      when(() => get(any())).thenAnswer((_) => retry.future);
      bloc.add(const ReportCaseEvent.started());
      await pumpEventQueue();
      expect(bloc.state.status, const StateStatus.error(_failure));
      expect(bloc.state.retrying, isTrue);

      final value = _MockReportCase();
      retry.complete(Right(value));
      await pumpEventQueue();
      expect(bloc.state.status, const StateStatus.success());
      expect(bloc.state.retrying, isFalse);
      expect(bloc.state.reportCase, same(value));
    });
  });

  group('BlockedUsersBloc retry', () {
    test('a failed retry shows the new failure', () async {
      final list = _MockList();
      final bloc = BlockedUsersBloc(list, _MockUnblock());
      addTearDown(bloc.close);
      when(() => list(any())).thenAnswer((_) async => const Left(_failure));
      bloc.add(const BlockedUsersEvent.started());
      await pumpEventQueue();

      final retry = Completer<Either<Failure, List<BlockedUser>>>();
      when(() => list(any())).thenAnswer((_) => retry.future);
      bloc.add(const BlockedUsersEvent.started());
      await pumpEventQueue();
      expect(bloc.state.status, const StateStatus.error(_failure));
      expect(bloc.state.retrying, isTrue);
      // The unblock notice is not raised by the load.
      expect(bloc.state.failure, isNull);

      retry.complete(const Left(_timeout));
      await pumpEventQueue();
      expect(bloc.state.status, const StateStatus.error(_timeout));
      expect(bloc.state.retrying, isFalse);
    });
  });

  group('load states', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
          ClientSafetyLocalizations.delegate,
        ],
        supportedLocales: ClientSafetyLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

    KezinButton retryButton(WidgetTester tester) =>
        tester.widget<KezinButton>(find.byType(KezinButton));

    for (final (name, build) in [
      (
        'SafetyLoadState',
        ({Failure? failure, bool retrying = false, VoidCallback? onRetry}) =>
            SafetyLoadState(
              failure: failure,
              retrying: retrying,
              onRetry: onRetry ?? () {},
            ),
      ),
      (
        'ReportFormLoadState',
        ({Failure? failure, bool retrying = false, VoidCallback? onRetry}) =>
            ReportFormLoadState(
              failure: failure,
              retrying: retrying,
              onRetry: onRetry ?? () {},
            ),
      ),
    ]) {
      testWidgets('$name: retrying keeps the error, Retry loads', (
        tester,
      ) async {
        var taps = 0;
        await pump(
          tester,
          build(failure: _failure, retrying: true, onRetry: () => taps++),
        );

        expect(find.text('No connection'), findsOneWidget);
        expect(retryButton(tester).loading, isTrue);
        await tester.tap(find.byType(KezinButton), warnIfMissed: false);
        expect(taps, 0);
      });
    }
  });
}
