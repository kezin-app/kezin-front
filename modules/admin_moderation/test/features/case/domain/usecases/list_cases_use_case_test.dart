import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockRepository extends Mock implements CaseRepository {}

void main() {
  late _MockRepository repository;
  late ListCasesUseCase useCase;
  const query = CaseListQuery.reporter('user-reporter');

  setUpAll(() => registerFallbackValue(query));

  setUp(() {
    repository = _MockRepository();
    useCase = ListCasesUseCase(repository);
  });

  test('lists the page of the query', () async {
    when(
      () => repository.listCases(
        query: any(named: 'query'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Right(caseListPage([caseListItem('1'), caseListItem('2')])),
    );

    final result = await useCase(const ListCasesParams(query: query, page: 2));

    expect(
      result.getOrElse(() => throw StateError('failed')).items,
      hasLength(2),
    );
    verify(() => repository.listCases(query: query, page: 2)).called(1);
  });

  test('the case the list is shown in is left out and not counted', () async {
    when(
      () => repository.listCases(
        query: any(named: 'query'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Right(caseListPage([caseListItem('1'), caseListItem('2')])),
    );

    final page = (await useCase(
      const ListCasesParams(query: query, excludeCaseId: 'case-1'),
    )).getOrElse(() => throw StateError('failed'));

    expect(page.items.map((i) => i.caseId), ['case-2']);
    expect(page.totalItems, 1);
  });

  test('a page below 1 is asked as the first page', () async {
    when(
      () => repository.listCases(
        query: any(named: 'query'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Right(caseListPage(const [])));

    await useCase(const ListCasesParams(query: query, page: 0));

    verify(() => repository.listCases(query: query, page: 1)).called(1);
  });

  test('a failure comes back as it is', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(
      () => repository.listCases(
        query: any(named: 'query'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const ListCasesParams(query: query));

    expect(result, const Left<Failure, CaseListPage>(failure));
  });
}
