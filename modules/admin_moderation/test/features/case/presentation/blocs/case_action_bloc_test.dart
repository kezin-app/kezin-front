import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/case_action_fixtures.dart';
import '../../../../helpers/case_fixtures.dart';

class _MockApply extends Mock implements ApplyActionUseCase {}

const _params = ApplyActionParams(
  request: ActionRequest(
    caseId: 'case-1',
    type: CaseActionType.warn,
    targetType: ReportTargetType.user,
    targetId: 'user-1',
    ruleCode: 'P6',
    reason: 'Fraud',
  ),
);

void main() {
  late _MockApply useCase;

  setUpAll(() => registerFallbackValue(_params));
  setUp(() => useCase = _MockApply());

  blocTest<CaseActionBloc, CaseActionState>(
    'the applied action is held after loading',
    setUp: () => when(() => useCase(any())).thenAnswer(
      (_) async => Right(AppliedAction(action: caseAction())),
    ),
    build: () => caseActionBloc(useCase),
    act: (bloc) => bloc.add(const CaseActionSubmittedEvent(_params)),
    expect: () => [
      isA<CaseActionState>().having(
        (s) => s.status.isLoading,
        'loading',
        isTrue,
      ),
      isA<CaseActionState>()
          .having((s) => s.status, 'status', isA<SuccessStateStatus>())
          .having((s) => s.applied?.action.id, 'action', 'action-1'),
    ],
  );

  blocTest<CaseActionBloc, CaseActionState>(
    'a failure is held as the failure',
    setUp: () => when(() => useCase(any())).thenAnswer(
      (_) async => const Left(UnauthorizedFailure(source: 'test')),
    ),
    build: () => caseActionBloc(useCase),
    act: (bloc) => bloc.add(const CaseActionSubmittedEvent(_params)),
    expect: () => [
      isA<CaseActionState>().having(
        (s) => s.status.isLoading,
        'loading',
        isTrue,
      ),
      isA<CaseActionState>().having((s) => s.failure, 'failure', isNotNull),
    ],
  );

  blocTest<CaseActionBloc, CaseActionState>(
    'a second tap while a request runs is ignored',
    setUp: () => when(() => useCase(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return Right(AppliedAction(action: caseAction()));
    }),
    build: () => caseActionBloc(useCase),
    act: (bloc) => bloc
      ..add(const CaseActionSubmittedEvent(_params))
      ..add(const CaseActionSubmittedEvent(_params)),
    wait: const Duration(milliseconds: 60),
    verify: (_) => verify(() => useCase(any())).called(1),
  );

  blocTest<CaseActionBloc, CaseActionState>(
    'reset forgets the last result',
    setUp: () => when(() => useCase(any())).thenAnswer(
      (_) async => Right(AppliedAction(action: caseAction())),
    ),
    build: () => caseActionBloc(useCase),
    act: (bloc) async {
      bloc.add(const CaseActionSubmittedEvent(_params));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const CaseActionResetEvent());
    },
    wait: const Duration(milliseconds: 40),
    expect: () => [
      isA<CaseActionState>(),
      isA<CaseActionState>(),
      isA<CaseActionState>()
          .having((s) => s.applied, 'applied', isNull)
          .having((s) => s.status, 'status', isA<InitialStateStatus>()),
    ],
  );
}
