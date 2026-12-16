import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/repositories/queue_repository.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/get_queue_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/queue_fixtures.dart';

class _MockRepository extends Mock implements QueueRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late GetQueueUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = GetQueueUseCase(repository, session);
    registerFallbackValue(QueueFilter.none);
    when(
      () => repository.listQueue(
        filter: any(named: 'filter'),
        page: any(named: 'page'),
        assigneeStaffId: any(named: 'assigneeStaffId'),
      ),
    ).thenAnswer((_) async => Right(queuePage([queueItem('1')])));
  });

  test('loads the page for the filter', () async {
    final result = await useCase(
      const GetQueueParams(filter: QueueFilter.none),
    );

    expect(result.isRight(), isTrue);
    verify(
      () => repository.listQueue(
        filter: QueueFilter.none,
        page: 1,
      ),
    ).called(1);
    // Without a signed-in role nothing may be registered.
    expect(
      result.getOrElse(() => throw StateError('no page')).canRegister,
      isFalse,
    );
  });

  test('every role but Support may register a case', () async {
    for (final role in AdminStaffRole.values) {
      when(() => session.currentStaff).thenReturn(
        AdminCurrentStaff(
          userId: 'staff-1',
          email: 'm@example.test',
          displayName: 'M',
          role: role,
        ),
      );

      final result = await useCase(
        const GetQueueParams(filter: QueueFilter.none),
      );

      expect(
        result.getOrElse(() => throw StateError('no page')).canRegister,
        role != AdminStaffRole.support,
        reason: role.name,
      );
    }
  });

  test('assigned to me sends the signed-in staff id', () async {
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-1',
        email: 'm@example.test',
        displayName: 'M',
        role: AdminStaffRole.moderator,
      ),
    );
    const filter = QueueFilter(assignee: QueueAssigneeFilter.me);

    await useCase(const GetQueueParams(filter: filter, page: 3));

    verify(
      () => repository.listQueue(
        filter: filter,
        page: 3,
        assigneeStaffId: 'staff-1',
      ),
    ).called(1);
  });

  test('assigned to me without a session fails without a request', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(
      const GetQueueParams(
        filter: QueueFilter(assignee: QueueAssigneeFilter.me),
      ),
    );

    expect(
      result.swap().getOrElse(() => throw StateError('ok')),
      isA<UnauthorizedFailure>(),
    );
    verifyNever(
      () => repository.listQueue(
        filter: any(named: 'filter'),
        page: any(named: 'page'),
        assigneeStaffId: any(named: 'assigneeStaffId'),
      ),
    );
  });

  test('a page below 1 loads the first page', () async {
    await useCase(const GetQueueParams(filter: QueueFilter.none, page: 0));
    verify(
      () => repository.listQueue(
        filter: QueueFilter.none,
        page: 1,
      ),
    ).called(1);
  });

  test('passes a failure on', () async {
    when(
      () => repository.listQueue(
        filter: any(named: 'filter'),
        page: any(named: 'page'),
        assigneeStaffId: any(named: 'assigneeStaffId'),
      ),
    ).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    final result = await useCase(
      const GetQueueParams(filter: QueueFilter.none),
    );
    expect(result.isLeft(), isTrue);
  });
}
