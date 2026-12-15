import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/data/datasources/assignable_staff_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_moderation/src/features/case/data/repositories/case_repository_impl.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:core/core.dart' hide PaginationMeta;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSource extends Mock implements CaseRemoteDataSource {}

class _MockStaff extends Mock implements AssignableStaffRemoteDataSource {}

void main() {
  late _MockSource source;
  late _MockStaff staff;
  late CaseRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const CaseListRemoteRequest(pageNumber: 1, limit: 20),
    );
    registerFallbackValue(AdminReportSeverity.s1);
  });

  setUp(() {
    source = _MockSource();
    staff = _MockStaff();
    repository = CaseRepositoryImpl(source, staff);
  });

  AdminReportCasePageResponse page() => const AdminReportCasePageResponse(
    items: [],
    pagination: PaginationMeta(
      page: 2,
      limit: 20,
      totalItems: 25,
      totalPages: 2,
      hasNext: false,
      hasPrevious: true,
    ),
  );

  group('listCases', () {
    test('a group query asks for its case_group_id, 20 a page', () async {
      when(() => source.listCases(any())).thenAnswer((_) async => page());

      final result = await repository.listCases(
        query: const CaseListQuery.group('g-1'),
        page: 2,
      );

      final loaded = result.getOrElse(() => throw StateError('failed'));
      expect(loaded.page, 2);
      expect(loaded.totalItems, 25);
      final request =
          verify(() => source.listCases(captureAny())).captured.single
              as CaseListRemoteRequest;
      expect(request.caseGroupId, 'g-1');
      expect(request.pageNumber, 2);
      expect(request.limit, 20);
      expect(request.reporterUserId, isNull);
      expect(request.targetOwnerUserId, isNull);
    });

    test('a party query asks by reporter or by owner', () async {
      when(() => source.listCases(any())).thenAnswer((_) async => page());

      await repository.listCases(
        query: const CaseListQuery.reporter('u-1'),
        page: 1,
      );
      await repository.listCases(
        query: const CaseListQuery.targetOwner('u-2'),
        page: 1,
      );

      final requests = verify(
        () => source.listCases(captureAny()),
      ).captured.cast<CaseListRemoteRequest>();
      expect(requests[0].reporterUserId, 'u-1');
      expect(requests[1].targetOwnerUserId, 'u-2');
    });

    test('a 403 is a forbidden failure', () async {
      when(() => source.listCases(any())).thenThrow(
        fakeAdminApiError(
          path: '/v1/admin/reports/cases',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        ),
      );

      final result = await repository.listCases(
        query: const CaseListQuery.group('g-1'),
        page: 1,
      );

      expect(
        result.swap().getOrElse(() => throw StateError('passed')).isForbidden,
        isTrue,
      );
    });

    test('a connection error is a no-connection failure', () async {
      when(() => source.listCases(any())).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/v1/admin/reports/cases'),
          reason: 'offline',
        ),
      );

      final result = await repository.listCases(
        query: const CaseListQuery.group('g-1'),
        page: 1,
      );

      expect(
        result.swap().getOrElse(() => throw StateError('passed')),
        isA<NoConnectionFailure>(),
      );
    });
  });

  group('getCase and assignCase', () {
    test('a missing case keeps its error code', () async {
      when(() => source.getCase('x')).thenThrow(
        fakeAdminApiError(
          path: '/v1/admin/reports/cases/x',
          statusCode: 404,
          errorCode: 'REPORT_CASE_NOT_FOUND',
        ),
      );

      final failure = (await repository.getCase(
        'x',
      )).swap().getOrElse(() => throw StateError('passed'));

      expect(failure.details?.statusCode, 404);
      expect((failure as AdminApiFailure).errorCode, 'REPORT_CASE_NOT_FOUND');
    });

    test('a closed case keeps its 409 code on assignment', () async {
      when(
        () => source.assignCase(
          caseId: any(named: 'caseId'),
          assigneeStaffId: any(named: 'assigneeStaffId'),
        ),
      ).thenThrow(
        fakeAdminApiError(
          path: '/v1/admin/reports/cases/x/assignee',
          method: 'PUT',
          statusCode: 409,
          errorCode: 'ADMIN_REPORT_CASE_CLOSED',
        ),
      );

      final failure = (await repository.assignCase(
        caseId: 'x',
        assigneeStaffId: 's-1',
      )).swap().getOrElse(() => throw StateError('passed'));

      expect(
        (failure as AdminApiFailure).errorCode,
        'ADMIN_REPORT_CASE_CLOSED',
      );
    });
  });

  group('triageCase', () {
    test('sends the severity and the note, as the API enum', () async {
      when(
        () => source.triageCase(
          caseId: any(named: 'caseId'),
          severity: any(named: 'severity'),
          note: any(named: 'note'),
        ),
      ).thenThrow(
        fakeAdminApiError(
          path: '/v1/admin/reports/cases/x/triage',
          method: 'POST',
          statusCode: 409,
          errorCode: 'ADMIN_REPORT_CASE_CLOSED',
        ),
      );

      final failure = (await repository.triageCase(
        caseId: 'x',
        severity: ReportSeverity.s1,
        note: 'n',
      )).swap().getOrElse(() => throw StateError('passed'));

      verify(
        () => source.triageCase(
          caseId: 'x',
          severity: AdminReportSeverity.s1,
          note: 'n',
        ),
      ).called(1);
      expect(
        (failure as AdminApiFailure).errorCode,
        'ADMIN_REPORT_CASE_CLOSED',
      );
    });
  });

  test('lists the assignable staff', () async {
    when(() => staff.listAssignableStaff()).thenAnswer(
      (_) async => const [ReportStaffRef(userId: 's-1', displayName: 'A')],
    );

    final result = await repository.listAssignableStaff();

    expect(
      result.getOrElse(() => throw StateError('failed')).single.userId,
      's-1',
    );
  });

  test('a malformed id reads as not found', () async {
    when(() => source.getCase(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/reports',
        statusCode: 422,
        errorCode: 'VALIDATION_FAILED',
      ),
    );

    final failure = (await repository.getCase('not-an-id')).fold(
      (failure) => failure,
      (_) => fail('failed'),
    );

    expect(failure.details?.statusCode, 404);
    expect(
      failure is AdminApiFailure ? failure.errorCode : null,
      'REPORT_CASE_NOT_FOUND',
    );
  });
}
