import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_filter.dart';
import 'package:admin_compliance/src/features/access_log/domain/repositories/access_log_repository.dart';
import 'package:admin_compliance/src/features/access_log/domain/usecases/list_access_log_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements AccessLogRepository {}

void main() {
  late _MockRepository repository;
  late MockSession session;
  late ListAccessLogUseCase useCase;

  setUpAll(() => registerFallbackValue(AccessLogFilter.none));

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(
      () => repository.list(
        filter: any(named: 'filter'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => Right(pageOf([accessEntry()])));
    useCase = ListAccessLogUseCase(repository, session);
  });

  for (final role in [AdminStaffRole.superAdmin, AdminStaffRole.admin]) {
    test('${role.name} reads the access log', () async {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      expect((await useCase(const ListAccessLogParams())).isRight(), isTrue);
    });
  }

  for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
    test('${role.name} is forbidden without a request', () async {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      final result = await useCase(const ListAccessLogParams());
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
  }

  test('a filter the server would refuse is refused first', () async {
    final result = await useCase(
      const ListAccessLogParams(filter: AccessLogFilter(actorId: 'x')),
    );
    expect(
      (result.swap().toOption().toNullable() as AdminApiFailure?)?.errorCode,
      'VALIDATION_ERROR',
    );
  });
}
