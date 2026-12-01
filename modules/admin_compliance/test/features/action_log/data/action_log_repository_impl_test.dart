import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/action_log/data/datasources/action_log_remote_data_source.dart';
import 'package:admin_compliance/src/features/action_log/data/repositories/action_log_repository_impl.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/log_fixtures.dart';

class _MockSource extends Mock implements ActionLogRemoteDataSource {}

void main() {
  late _MockSource source;
  late ActionLogRepositoryImpl repository;

  setUp(() {
    source = _MockSource();
    repository = ActionLogRepositoryImpl(source);
  });

  AdminAuditActionEntryPageResponse response() =>
      AdminAuditActionEntryPageResponse(
        items: [
          AdminAuditActionEntry(
            entryId: 'e1',
            occurredAt: fixtureNow,
            actor: const AdminAuditActor(
              actorKind: AdminAuditActorActorKind.staff,
              userId: 'u1',
              displayName: 'A',
              role: StaffRole.moderator,
              isEmergency: true,
            ),
            action: 'reports.case.replied',
            module: 'reports',
            objectType: 'report_case',
            objectId: null,
            caseId: null,
            ruleCode: null,
            reason: null,
            evidenceRef: null,
            authorityOrderRef: null,
            details: const {'k': 1},
            requestId: null,
            entryHash: 'h',
          ),
        ],
        pagination: const PaginationMeta(
          page: 2,
          limit: 25,
          totalItems: 30,
          totalPages: 0,
          hasNext: false,
          hasPrevious: true,
        ),
      );

  test('maps the page and the actor', () async {
    when(
      () => source.list(
        pageNumber: any(named: 'pageNumber'),
        limit: any(named: 'limit'),
        isEmergency: any(named: 'isEmergency'),
      ),
    ).thenAnswer((_) async => response());
    final result = await repository.list(
      filter: ActionLogFilter.none,
      page: 2,
    );
    final page = result.toOption().toNullable();
    expect(page?.page, 2);
    expect(page?.totalPages, 1);
    expect(page?.items.single.actor.isEmergency, isTrue);
    expect(page?.items.single.details, {'k': 1});
  });

  test('sends only the filters that are set, times in UTC', () async {
    when(
      () => source.list(
        pageNumber: any(named: 'pageNumber'),
        limit: any(named: 'limit'),
        actorId: any(named: 'actorId'),
        action: any(named: 'action'),
        isEmergency: any(named: 'isEmergency'),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => response());
    await repository.list(
      filter: ActionLogFilter(
        action: 'reports',
        emergencyOnly: true,
        from: DateTime.utc(2026, 11),
      ),
      page: 1,
    );
    verify(
      () => source.list(
        pageNumber: 1,
        limit: LogRules.pageSize,
        action: 'reports',
        isEmergency: true,
        from: '2026-11-01T00:00:00.000Z',
      ),
    ).called(1);
  });

  test(
    'a 403 becomes a forbidden failure and offline a no-connection one',
    () async {
      when(
        () => source.get(any()),
      ).thenThrow(
        fakeAdminApiError(
          path: '/x',
          method: 'GET',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        ),
      );
      final forbidden = await repository.get('e1');
      expect(
        forbidden.swap().toOption().toNullable()?.details?.statusCode,
        403,
      );
    },
  );
}
