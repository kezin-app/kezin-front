import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockGet extends Mock implements GetCaseUseCase {}

class _MockAssign extends Mock implements AssignCaseUseCase {}

class _MockList extends Mock implements ListCasesUseCase {}

class _MockTriage extends Mock implements TriageCaseUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(
      const AssignCaseParams(caseId: 'x', assignee: CaseAssigneeMe()),
    );
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
    );
  });

  group('CaseTriageBloc', () {
    late _MockTriage useCase;

    setUp(() {
      useCase = _MockTriage();
      registerFallbackValue(
        const TriageCaseParams(caseId: 'x', severity: ReportSeverity.s1),
      );
    });

    blocTest<CaseTriageBloc, CaseTriageState>(
      'submitted calls the use case once and holds the triaged case',
      setUp: () => when(() => useCase(any())).thenAnswer(
        (_) async => Right(caseDetail(status: ReportCaseStatus.triaged)),
      ),
      build: () => CaseTriageBloc(useCase),
      act: (bloc) => bloc.add(
        const CaseTriageSubmittedEvent(
          caseId: 'case-1',
          severity: ReportSeverity.s2,
          note: 'n',
        ),
      ),
      expect: () => [
        isA<CaseTriageState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<CaseTriageState>()
            .having((s) => s.status.isSuccess, 'success', isTrue)
            .having(
              (s) => s.triaged?.status,
              'status',
              ReportCaseStatus.triaged,
            ),
      ],
      verify: (_) => verify(
        () => useCase(
          const TriageCaseParams(
            caseId: 'case-1',
            severity: ReportSeverity.s2,
            note: 'n',
          ),
        ),
      ).called(1),
    );

    blocTest<CaseTriageBloc, CaseTriageState>(
      'a failure is held as the failure',
      setUp: () => when(() => useCase(any())).thenAnswer(
        (_) async => const Left(UnauthorizedFailure(source: 'test')),
      ),
      build: () => CaseTriageBloc(useCase),
      act: (bloc) => bloc.add(
        const CaseTriageSubmittedEvent(
          caseId: 'case-1',
          severity: ReportSeverity.s2,
        ),
      ),
      expect: () => [
        isA<CaseTriageState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<CaseTriageState>().having((s) => s.failure, 'failure', isNotNull),
      ],
    );

    blocTest<CaseTriageBloc, CaseTriageState>(
      'a second tap while a request runs is ignored',
      setUp: () => when(() => useCase(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return Right(caseDetail(status: ReportCaseStatus.triaged));
      }),
      build: () => CaseTriageBloc(useCase),
      act: (bloc) => bloc
        ..add(
          const CaseTriageSubmittedEvent(
            caseId: 'case-1',
            severity: ReportSeverity.s2,
          ),
        )
        ..add(
          const CaseTriageSubmittedEvent(
            caseId: 'case-1',
            severity: ReportSeverity.s4,
          ),
        ),
      wait: const Duration(milliseconds: 60),
      verify: (_) => verify(() => useCase(any())).called(1),
    );
  });

  group('CaseBloc', () {
    late _MockGet useCase;
    final opened = openedCase(caseDetail());

    setUp(() {
      useCase = _MockGet();
      when(() => useCase(any())).thenAnswer((_) async => Right(opened));
    });

    CaseBloc build() => CaseBloc(useCase, now: () => fixtureNow);

    blocTest<CaseBloc, CaseState>(
      'started loads the case',
      build: build,
      act: (bloc) => bloc.add(const CaseStartedEvent('case-1')),
      expect: () => [
        isA<CaseState>().having((s) => s.status.isLoading, 'loading', isTrue),
        isA<CaseState>()
            .having((s) => s.status.isSuccess, 'success', isTrue)
            .having((s) => s.opened, 'opened', opened)
            .having((s) => s.loadedAt, 'loadedAt', fixtureNow),
      ],
      verify: (_) =>
          verify(() => useCase(const GetCaseParams('case-1'))).called(1),
    );

    blocTest<CaseBloc, CaseState>(
      'a failure keeps no case and carries the failure',
      build: () {
        when(() => useCase(any())).thenAnswer(
          (_) async => const Left(NoConnectionFailure(source: 'test')),
        );
        return build();
      },
      act: (bloc) => bloc.add(const CaseStartedEvent('case-1')),
      expect: () => [
        isA<CaseState>().having((s) => s.status.isLoading, 'loading', isTrue),
        isA<CaseState>()
            .having((s) => s.failure, 'failure', isA<NoConnectionFailure>())
            .having((s) => s.opened, 'opened', isNull),
      ],
    );

    blocTest<CaseBloc, CaseState>(
      'refresh reloads the same case and keeps it on screen while it runs',
      build: build,
      seed: () => CaseState(
        status: const StateStatus.success(),
        caseId: 'case-1',
        opened: opened,
        loadedAt: fixtureNow,
      ),
      act: (bloc) => bloc.add(const CaseRefreshedEvent()),
      expect: () => [
        isA<CaseState>()
            .having((s) => s.status.isLoading, 'loading', isTrue)
            .having((s) => s.opened, 'opened', opened),
        isA<CaseState>().having((s) => s.status.isSuccess, 'success', isTrue),
      ],
      verify: (_) =>
          verify(() => useCase(const GetCaseParams('case-1'))).called(1),
    );

    blocTest<CaseBloc, CaseState>(
      'refresh before a case is open asks for nothing',
      build: build,
      act: (bloc) => bloc.add(const CaseRefreshedEvent()),
      expect: () => const <CaseState>[],
      verify: (_) => verifyNever(() => useCase(any())),
    );

    blocTest<CaseBloc, CaseState>(
      'a replaced detail keeps the role and the staff list',
      build: build,
      seed: () => CaseState(
        status: const StateStatus.success(),
        caseId: 'case-1',
        opened: openedCase(caseDetail(), staff: const [moderatorRef]),
      ),
      act: (bloc) => bloc.add(
        CaseReplacedEvent(caseDetail(assignee: moderatorRef)),
      ),
      expect: () => [
        isA<CaseState>()
            .having(
              (s) => s.opened?.detail.assignee,
              'assignee',
              moderatorRef,
            )
            .having((s) => s.opened?.assignableStaff, 'staff', [moderatorRef])
            .having((s) => s.opened?.canAssign, 'canAssign', isTrue),
      ],
    );
  });

  group('CaseAssignmentBloc', () {
    late _MockAssign useCase;

    setUp(() => useCase = _MockAssign());

    blocTest<CaseAssignmentBloc, CaseAssignmentState>(
      'a request assigns and carries the case the server returned',
      build: () {
        when(() => useCase(any())).thenAnswer(
          (_) async => Right(caseDetail(assignee: moderatorRef)),
        );
        return CaseAssignmentBloc(useCase);
      },
      act: (bloc) => bloc.add(
        const CaseAssignmentRequestedEvent(
          caseId: 'case-1',
          assignee: CaseAssigneeMe(),
        ),
      ),
      expect: () => [
        isA<CaseAssignmentState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<CaseAssignmentState>()
            .having((s) => s.status.isSuccess, 'success', isTrue)
            .having((s) => s.assigned?.assignee, 'assignee', moderatorRef),
      ],
      verify: (_) => verify(
        () => useCase(
          const AssignCaseParams(caseId: 'case-1', assignee: CaseAssigneeMe()),
        ),
      ).called(1),
    );

    blocTest<CaseAssignmentBloc, CaseAssignmentState>(
      'a failure is carried',
      build: () {
        when(() => useCase(any())).thenAnswer(
          (_) async => const Left(NoConnectionFailure(source: 'test')),
        );
        return CaseAssignmentBloc(useCase);
      },
      act: (bloc) => bloc.add(
        const CaseAssignmentRequestedEvent(
          caseId: 'case-1',
          assignee: CaseAssigneeNobody(),
        ),
      ),
      expect: () => [
        isA<CaseAssignmentState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<CaseAssignmentState>().having(
          (s) => s.failure,
          'failure',
          isA<NoConnectionFailure>(),
        ),
      ],
    );

    test('a second request while one runs is ignored', () async {
      final calls = <AssignCaseParams>[];
      when(() => useCase(any())).thenAnswer((invocation) async {
        calls.add(invocation.positionalArguments.first as AssignCaseParams);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return Right(caseDetail());
      });
      final bloc = CaseAssignmentBloc(useCase);
      addTearDown(bloc.close);

      bloc
        ..add(
          const CaseAssignmentRequestedEvent(
            caseId: 'case-1',
            assignee: CaseAssigneeMe(),
          ),
        )
        ..add(
          const CaseAssignmentRequestedEvent(
            caseId: 'case-1',
            assignee: CaseAssigneeNobody(),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(calls, hasLength(1));
    });
  });

  group('CaseListBloc', () {
    late _MockList useCase;
    const query = CaseListQuery.group('group-1');
    final first = caseListPage(
      [caseListItem('1')],
      totalPages: 2,
      totalItems: 21,
    );

    setUp(() {
      useCase = _MockList();
      when(() => useCase(any())).thenAnswer((_) async => Right(first));
    });

    CaseListBloc build() => CaseListBloc(useCase, now: () => fixtureNow);

    blocTest<CaseListBloc, CaseListState>(
      'started loads the first page of the query, without the shown case',
      build: build,
      act: (bloc) => bloc.add(
        const CaseListStartedEvent(query, excludeCaseId: 'case-9'),
      ),
      expect: () => [
        isA<CaseListState>().having(
          (s) => s.status.isLoading,
          'loading',
          isTrue,
        ),
        isA<CaseListState>()
            .having((s) => s.items, 'items', first.items)
            .having((s) => s.totalPages, 'pages', 2)
            .having((s) => s.loadedAt, 'loadedAt', fixtureNow),
      ],
      verify: (_) => verify(
        () => useCase(
          const ListCasesParams(query: query, excludeCaseId: 'case-9'),
        ),
      ).called(1),
    );

    blocTest<CaseListBloc, CaseListState>(
      'a page change asks for that page of the same query',
      build: build,
      act: (bloc) => bloc
        ..add(const CaseListStartedEvent(query))
        ..add(const CaseListPageChangedEvent(2)),
      verify: (_) => verify(
        () => useCase(const ListCasesParams(query: query, page: 2)),
      ).called(1),
    );

    blocTest<CaseListBloc, CaseListState>(
      'a failed page change goes back to the page still shown',
      build: () {
        var calls = 0;
        when(() => useCase(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? Right(first)
              : const Left(NoConnectionFailure(source: 'test'));
        });
        return build();
      },
      act: (bloc) async {
        bloc.add(const CaseListStartedEvent(query));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const CaseListPageChangedEvent(2));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.page, 1);
        expect(bloc.state.items, first.items);
        expect(bloc.state.failure, isA<NoConnectionFailure>());
      },
    );

    blocTest<CaseListBloc, CaseListState>(
      'refresh before the list has a query asks for nothing',
      build: build,
      act: (bloc) => bloc.add(const CaseListRefreshedEvent()),
      expect: () => const <CaseListState>[],
      verify: (_) => verifyNever(() => useCase(any())),
    );
  });
}
