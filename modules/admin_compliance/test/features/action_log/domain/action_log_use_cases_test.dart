import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:admin_compliance/src/features/action_log/domain/repositories/action_log_repository.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/get_action_log_entry_use_case.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/list_action_log_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements ActionLogRepository {}

void main() {
  late _MockRepository repository;
  late MockSession session;
  late ListActionLogUseCase list;
  late GetActionLogEntryUseCase get;

  setUpAll(() => registerFallbackValue(ActionLogFilter.none));

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff)
        .thenReturn(staffOf(AdminStaffRole.moderator));
    when(
      () => repository.list(
        filter: any(named: 'filter'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => Right(pageOf([actionEntry()])));
    when(() => repository.get(any()))
        .thenAnswer((_) async => Right(actionEntry()));
    list = ListActionLogUseCase(repository, session);
    get = GetActionLogEntryUseCase(repository, session);
  });

  group('ListActionLogUseCase', () {
    for (final role in [
      AdminStaffRole.superAdmin,
      AdminStaffRole.admin,
      AdminStaffRole.moderator,
    ]) {
      test('${role.name} reads the log', () async {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        final result = await list(const ListActionLogParams());
        expect(result.isRight(), isTrue);
      });
    }

    test('support makes no request and is forbidden', () async {
      when(() => session.currentStaff)
          .thenReturn(staffOf(AdminStaffRole.support));
      final result = await list(const ListActionLogParams());
      final failure = result.swap().toOption().toNullable();
      expect(failure, isA<AdminApiFailure>());
      expect(failure?.details?.statusCode, 403);
      verifyNever(
        () => repository.list(
          filter: any(named: 'filter'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      );
    });

    test('nobody signed in is unauthorized', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await list(const ListActionLogParams());
      expect(result.swap().toOption().toNullable(), isA<UnauthorizedFailure>());
    });

    test(
      'a filter of the wrong shape is refused before any request',
      () async {
        for (final filter in const [
          ActionLogFilter(actorId: 'nope'),
          ActionLogFilter(objectId: '123'),
          ActionLogFilter(caseId: 'case-1'),
          ActionLogFilter(action: 'reports.case'),
          ActionLogFilter(module: 'Reports'),
        ]) {
          final result = await list(ListActionLogParams(filter: filter));
          final failure = result.swap().toOption().toNullable();
          expect((failure as AdminApiFailure?)?.errorCode, 'VALIDATION_ERROR');
        }
        verifyNever(
          () => repository.list(
            filter: any(named: 'filter'),
            page: any(named: 'page'),
            limit: any(named: 'limit'),
          ),
        );
      },
    );

    test('a range that ends before it starts is refused', () async {
      final result = await list(
        ListActionLogParams(
          filter: ActionLogFilter(
            from: DateTime.utc(2026, 12),
            to: DateTime.utc(2026, 11),
          ),
        ),
      );
      expect(result.isLeft(), isTrue);
    });

    test('trims the filters and clamps the page', () async {
      await list(
        const ListActionLogParams(
          filter: ActionLogFilter(
            action: ' reports.case.replied ',
            emergencyOnly: true,
          ),
          page: 0,
        ),
      );
      final captured = verify(
        () => repository.list(
          filter: captureAny(named: 'filter'),
          page: captureAny(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).captured;
      expect(
        captured[0],
        const ActionLogFilter(
          action: 'reports.case.replied',
          emergencyOnly: true,
        ),
      );
      expect(captured[1], 1);
    });

    test('passes the server failure through', () async {
      when(
        () => repository.list(
          filter: any(named: 'filter'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      final result = await list(const ListActionLogParams());
      expect(
        result.swap().toOption().toNullable(),
        isA<NoConnectionFailure>(),
      );
    });
  });

  group('GetActionLogEntryUseCase', () {
    test('reads an entry', () async {
      final result = await get('entry-1');
      expect(result.isRight(), isTrue);
      verify(() => repository.get('entry-1')).called(1);
    });

    test('support is forbidden without a request', () async {
      when(() => session.currentStaff)
          .thenReturn(staffOf(AdminStaffRole.support));
      final result = await get('entry-1');
      expect(result.isLeft(), isTrue);
      verifyNever(() => repository.get(any()));
    });
  });
}
