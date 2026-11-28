import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_moderation/src/features/queue/data/repositories/queue_repository_impl.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_severity.dart';
import 'package:core/core.dart' hide PaginationMeta;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSource extends Mock implements QueueRemoteDataSource {}

void main() {
  late _MockSource source;
  late QueueRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const QueueRemoteRequest(
        pageNumber: 1,
        limit: 20,
        sortKey: 'legal_due_at',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
      ),
    );
  });

  setUp(() {
    source = _MockSource();
    repository = QueueRepositoryImpl(source);
  });

  AdminReportQueueItem dto({bool overdue = false}) => AdminReportQueueItem(
    itemKind: AdminReportQueueItemKind.caseGroup,
    caseId: null,
    caseGroupId: 'g-1',
    caseNumber: null,
    caseKind: AdminReportCaseKind.guestComplaint,
    title: 'Title',
    targetType: AdminReportTargetType.coverPhoto,
    category: const AdminReportCategoryCode('r5'),
    severity: AdminReportSeverity.s2,
    status: AdminReportCaseStatus.triaged,
    reportsCount: 3,
    deadlines: AdminReportDeadlines(
      createdAt: DateTime.utc(2026, 11),
      legalDueAt: DateTime.utc(2026, 11, 21),
      targetDueAt: DateTime.utc(2026, 11, 6),
      triageDueAt: null,
      deadlineAlertedAt: DateTime.utc(2026, 11, 17),
      overdueAt: null,
      isOverdue: overdue,
    ),
    assignee: const AdminReportStaffRef(
      userId: 'u-1',
      displayName: 'Mod',
      role: StaffRole.moderator,
    ),
  );

  test('asks for the legal deadline ascending and maps the page', () async {
    when(() => source.listQueue(any())).thenAnswer(
      (_) async => AdminReportQueueItemPageResponse(
        items: [dto(overdue: true)],
        pagination: const PaginationMeta(
          page: 2,
          limit: 20,
          totalItems: 21,
          totalPages: 2,
          hasNext: false,
          hasPrevious: true,
        ),
      ),
    );

    final result = await repository.listQueue(
      filter: QueueFilter.none,
      page: 2,
    );

    final request =
        verify(() => source.listQueue(captureAny())).captured.single
            as QueueRemoteRequest;
    expect(request.sortKey, 'legal_due_at');
    expect(
      request.sortingMethod,
      AdminUsersListAccountDeletionsSortingMethod.asc,
    );
    expect(request.pageNumber, 2);
    expect(request.limit, 20);
    expect(request.itemKind, isNull);
    expect(request.overdueOnly, isNull);

    final page = result.getOrElse(() => throw StateError('failed'));
    expect(page.page, 2);
    expect(page.totalPages, 2);
    expect(page.totalItems, 21);
    final item = page.items.single;
    expect(item.caseGroupId, 'g-1');
    expect(item.caseId, isNull);
    expect(item.deadlines.isOverdue, isTrue);
    expect(item.deadlines.deadlineAlertedAt, DateTime.utc(2026, 11, 17));
    expect(item.assignee?.displayName, 'Mod');
    expect(item.categoryCode, 'r5');
    expect(item.reportsCount, 3);
  });

  test('sends every filter to the server', () async {
    when(() => source.listQueue(any())).thenAnswer(
      (_) async => const AdminReportQueueItemPageResponse(
        items: [],
        pagination: PaginationMeta(
          page: 1,
          limit: 20,
          totalItems: 0,
          totalPages: 1,
          hasNext: false,
          hasPrevious: false,
        ),
      ),
    );

    await repository.listQueue(
      filter: const QueueFilter(
        itemKind: QueueItemKind.invitationFile,
        caseKind: QueueCaseKind.eventReview,
        severity: QueueSeverity.s1,
        status: QueueCaseStatus.closed,
        assignee: QueueAssigneeFilter.me,
        overdueOnly: true,
      ),
      page: 1,
      assigneeStaffId: 'me-1',
    );
    await repository.listQueue(
      filter: const QueueFilter(assignee: QueueAssigneeFilter.unassigned),
      page: 1,
    );

    final requests = verify(
      () => source.listQueue(captureAny()),
    ).captured.cast<QueueRemoteRequest>();
    expect(requests.first.itemKind, AdminReportQueueItemKind.invitationFile);
    expect(requests.first.caseKind, [AdminReportCaseKind.eventReview]);
    expect(requests.first.severity, [AdminReportSeverity.s1]);
    expect(requests.first.status, [AdminReportCaseStatus.closed]);
    expect(requests.first.assigneeStaffId, 'me-1');
    expect(requests.first.unassigned, isNull);
    expect(requests.first.overdueOnly, isTrue);
    expect(requests.last.unassigned, isTrue);
    expect(requests.last.assigneeStaffId, isNull);
  });

  test('a 403 is a forbidden failure', () async {
    when(() => source.listQueue(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/reports/queue',
        method: 'GET',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      ),
    );
    final result = await repository.listQueue(
      filter: QueueFilter.none,
      page: 1,
    );
    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect(failure.isForbidden, isTrue);
  });

  test('a lost connection is a no-connection failure', () async {
    when(() => source.listQueue(any())).thenThrow(
      DioException.connectionError(
        requestOptions: RequestOptions(path: '/v1/admin/reports/queue'),
        reason: 'offline',
      ),
    );
    final result = await repository.listQueue(
      filter: QueueFilter.none,
      page: 1,
    );
    expect(
      result.swap().getOrElse(() => throw StateError('ok')),
      isA<NoConnectionFailure>(),
    );
  });
}
