import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_appeal_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_automated_decisions_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_decision/appeal_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_templates/appeal_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/automated_decisions/automated_decisions_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockDecide extends Mock implements DecideAppealUseCase {}

class _MockTemplates extends Mock implements ListAppealTemplatesUseCase {}

class _MockAutomated extends Mock implements ListAutomatedDecisionsUseCase {}

AutomatedDecision _decision() => AutomatedDecision(
  id: 'ad-1',
  userId: 'user-1',
  type: AutomatedDecisionType.eventAutoHide,
  metricName: 'event_reports',
  metricValue: 3,
  threshold: 3,
  unit: AutomatedDecisionUnit.count,
  isLifted: false,
  appliedAt: fixtureNow,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const ListAutomatedDecisionsParams('x'));
    registerFallbackValue(
      DecideAppealParams(
        detail: appealCase(),
        outcome: AppealOutcome.upheld,
        ruleCode: 'R6',
        reason: 'x',
        templateId: 'x',
        text: 'x',
      ),
    );
  });

  group('AppealDecisionBloc', () {
    late _MockDecide decide;
    final params = DecideAppealParams(
      detail: appealCase(),
      outcome: AppealOutcome.upheld,
      ruleCode: 'R6',
      reason: 'facts',
      templateId: 't',
      text: 'text',
    );

    setUp(() => decide = _MockDecide());

    blocTest<AppealDecisionBloc, AppealDecisionState>(
      'a decision is sent once and the closed case is held',
      setUp: () => when(() => decide(any())).thenAnswer(
        (_) async => Right(
          appealCase(
            status: ReportCaseStatus.closed,
            outcome: AppealOutcome.upheld,
          ),
        ),
      ),
      build: () => AppealDecisionBloc(decide),
      act: (bloc) => bloc.add(AppealDecisionSubmittedEvent(params)),
      expect: () => [
        isA<AppealDecisionState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<AppealDecisionState>()
            .having((s) => s.status, 'status', isA<SuccessStateStatus>())
            .having((s) => s.decided?.appealOutcome, 'outcome', isNotNull),
      ],
      verify: (_) => verify(() => decide(params)).called(1),
    );

    blocTest<AppealDecisionBloc, AppealDecisionState>(
      'a failure is held and a reset forgets it',
      setUp: () => when(() => decide(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      ),
      build: () => AppealDecisionBloc(decide),
      act: (bloc) async {
        bloc.add(AppealDecisionSubmittedEvent(params));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AppealDecisionResetEvent());
      },
      expect: () => [
        isA<AppealDecisionState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<AppealDecisionState>().having((s) => s.failure, 'f', isNotNull),
        const AppealDecisionState(),
      ],
    );
  });

  group('AppealTemplatesBloc', () {
    late _MockTemplates templates;

    setUp(() => templates = _MockTemplates());

    blocTest<AppealTemplatesBloc, AppealTemplatesState>(
      'loads once, then ignores a second request',
      setUp: () => when(() => templates(any())).thenAnswer(
        (_) async => const Right([
          ReplyTemplate(id: 'a', title: 'Upheld', body: 'Body'),
        ]),
      ),
      build: () => AppealTemplatesBloc(templates),
      act: (bloc) async {
        bloc.add(const AppealTemplatesRequestedEvent());
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AppealTemplatesRequestedEvent());
      },
      expect: () => [
        isA<AppealTemplatesState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<AppealTemplatesState>().having(
          (s) => s.templates.single.id,
          'id',
          'a',
        ),
      ],
      verify: (_) => verify(() => templates(any())).called(1),
    );

    blocTest<AppealTemplatesBloc, AppealTemplatesState>(
      'asks again after a failure',
      setUp: () {
        var calls = 0;
        when(() => templates(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? const Left(UnknownFailure(source: 'test'))
              : const Right(<ReplyTemplate>[]);
        });
      },
      build: () => AppealTemplatesBloc(templates),
      act: (bloc) async {
        bloc.add(const AppealTemplatesRequestedEvent());
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AppealTemplatesRequestedEvent());
      },
      verify: (bloc) => expect(bloc.state.status, isA<SuccessStateStatus>()),
    );
  });

  group('AutomatedDecisionsBloc', () {
    late _MockAutomated automated;

    setUp(() => automated = _MockAutomated());

    blocTest<AutomatedDecisionsBloc, AutomatedDecisionsState>(
      'loads the decisions of the user and reads them again on refresh',
      setUp: () => when(
        () => automated(any()),
      ).thenAnswer((_) async => Right([_decision()])),
      build: () => AutomatedDecisionsBloc(automated),
      act: (bloc) async {
        bloc.add(const AutomatedDecisionsStartedEvent('user-1'));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AutomatedDecisionsRefreshedEvent());
      },
      verify: (bloc) {
        expect(bloc.state.userId, 'user-1');
        expect(bloc.state.decisions.single.id, 'ad-1');
        verify(
          () => automated(const ListAutomatedDecisionsParams('user-1')),
        ).called(2);
      },
    );

    blocTest<AutomatedDecisionsBloc, AutomatedDecisionsState>(
      'a refresh without a user reads nothing',
      build: () => AutomatedDecisionsBloc(automated),
      act: (bloc) => bloc.add(const AutomatedDecisionsRefreshedEvent()),
      expect: () => const <AutomatedDecisionsState>[],
      verify: (_) => verifyNever(() => automated(any())),
    );

    blocTest<AutomatedDecisionsBloc, AutomatedDecisionsState>(
      'a failed refresh keeps the decisions on screen',
      setUp: () {
        var calls = 0;
        when(() => automated(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? Right([_decision()])
              : const Left(UnknownFailure(source: 'test'));
        });
      },
      build: () => AutomatedDecisionsBloc(automated),
      act: (bloc) async {
        bloc.add(const AutomatedDecisionsStartedEvent('user-1'));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AutomatedDecisionsRefreshedEvent());
      },
      verify: (bloc) {
        expect(bloc.state.failure, isNotNull);
        expect(bloc.state.decisions, hasLength(1));
      },
    );
  });
}
