import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_registered_cases.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_case_registration_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 11, 29, 12);
const _targetId = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';

AdminReportCaseRegisterRequest _request({
  AdminReportCaseRegisterRequestKind kind =
      AdminReportCaseRegisterRequestKind.guestComplaint,
  String? email = 'guest@example.test',
  DateTime? receivedAt,
  AdminReportTargetType targetType = AdminReportTargetType.event,
  String? targetId = _targetId,
  String category = 'r3',
}) => AdminReportCaseRegisterRequest(
  kind: kind,
  reporterEmail: email,
  receivedAt: receivedAt ?? _now.subtract(const Duration(days: 2)),
  targetType: targetType,
  targetId: targetId,
  category: AdminReportCategoryCode(category),
  description: 'The guest could not sign in and asks why.',
);

String? _code(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map<String, Object?>) return null;
  final details = data['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

void main() {
  late FakeRegisteredCases registered;
  late FakeCaseRegistrationRemoteDataSource source;
  late FakeQueueRemoteDataSource queue;
  late FakeCaseRemoteDataSource cases;

  setUp(() {
    registered = FakeRegisteredCases();
    source = FakeCaseRegistrationRemoteDataSource.withClock(
      registered,
      () => _now,
    );
    queue = FakeQueueRemoteDataSource.withClock(
      () => _now,
      registered: registered,
    );
    cases = FakeCaseRemoteDataSource.withClock(
      () => _now,
      registered: registered,
    );
  });

  Future<List<AdminReportQueueItem>> queueItems() async =>
      (await queue.listQueue(
        const QueueRemoteRequest(
          pageNumber: 1,
          limit: 100,
          sortKey: 'legal_due_at',
          sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
        ),
      )).items;

  test(
    'a guest complaint enters the queue with 20 days from the receipt',
    () async {
      final receivedAt = _now.subtract(const Duration(days: 5, hours: 3));

      final response = await source.register(
        _request(receivedAt: receivedAt),
      );

      expect(response.dueAt, receivedAt.add(const Duration(days: 20)));
      final item = (await queueItems()).singleWhere(
        (item) => item.caseId == response.caseId,
      );
      expect(item.caseKind, AdminReportCaseKind.guestComplaint);
      expect(item.deadlines.legalDueAt, response.dueAt);
      expect(item.deadlines.createdAt, receivedAt);
      expect(item.status, AdminReportCaseStatus.received);
      final opened = await cases.getCase(response.caseId);
      expect(opened.reporterEmail, 'guest@example.test');
      expect(opened.source, AdminReportCaseResponseSource.staffRegistered);
      expect(opened.target.targetId, _targetId);
    },
  );

  test('a staff case is received now and has no reporter reply', () async {
    final response = await source.register(
      _request(
        kind: AdminReportCaseRegisterRequestKind.staffReport,
        email: null,
        receivedAt: _now,
        targetType: AdminReportTargetType.user,
        category: 'r2',
      ),
    );

    expect(response.dueAt, _now.add(const Duration(days: 20)));
    final opened = await cases.getCase(response.caseId);
    expect(opened.kind, AdminReportCaseKind.staffReport);
    expect(opened.reporter, isNull);
    expect(opened.reporterEmail, isNull);
    expect(opened.reply, isNull);
  });

  test('numbers are given one after another', () async {
    final first = await source.register(_request());
    final second = await source.register(_request());

    expect(first.caseNumber, 'C-2026-0600');
    expect(second.caseNumber, 'C-2026-0601');
  });

  test('the platform needs no target id', () async {
    final response = await source.register(
      _request(targetType: AdminReportTargetType.platform, targetId: null),
    );

    expect(response.caseNumber, startsWith('C-2026-'));
  });

  test('its errors are the contract codes', () async {
    Future<String?> codeOf(AdminReportCaseRegisterRequest request) async {
      try {
        await source.register(request);
      } on Object catch (error) {
        return _code(error);
      }
      return null;
    }

    expect(
      await codeOf(
        _request(
          targetId: FakeCaseRegistrationRemoteDataSource.unknownTargetId,
        ),
      ),
      'REPORT_TARGET_NOT_FOUND',
    );
    expect(
      await codeOf(_request(category: 'p3')),
      'REPORT_CATEGORY_NOT_ALLOWED',
    );
    expect(await codeOf(_request(targetId: null)), 'REPORT_TARGET_ID_REQUIRED');
    expect(await codeOf(_request(email: null)), 'VALIDATION_ERROR');
    expect(
      await codeOf(_request(receivedAt: _now.add(const Duration(days: 1)))),
      'VALIDATION_ERROR',
    );
    expect(registered.all, isEmpty);
  });
}
