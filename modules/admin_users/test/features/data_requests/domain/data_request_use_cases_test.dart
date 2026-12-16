import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/list_data_requests_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/verify_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/create_data_request_use_case.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/execute_data_request_use_case.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/list_data_requests_use_case.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/verify_data_request_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/data_request_fixtures.dart';

class _MockRepository extends Mock implements DataRequestRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 's',
  email: 's@example.test',
  displayName: 'S',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (f) => f is AdminApiFailure ? f.errorCode : f.runtimeType.toString(),
  (_) => null,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;

  setUpAll(() {
    registerFallbackValue(const ListDataRequestsParams(userId: 'u'));
    registerFallbackValue(
      const CreateDataRequestParams(
        userId: 'u',
        kind: DataRequestKind.export,
        channel: DataRequestChannel.email,
      ),
    );
    registerFallbackValue(
      const VerifyDataRequestParams(userId: 'u', requestId: 'r', code: '1'),
    );
    registerFallbackValue(
      const ExecuteDataRequestParams(userId: 'u', requestId: 'r'),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));
    when(() => repository.list(any())).thenAnswer(
      (_) async => Right(requestPage([requestOf()])),
    );
    when(() => repository.create(any())).thenAnswer(
      (_) async => Right(requestOf()),
    );
    when(() => repository.verify(any())).thenAnswer(
      (_) async => Right(requestOf(status: DataRequestStatus.verified)),
    );
    when(() => repository.execute(any())).thenAnswer(
      (_) async => Right(requestOf(status: DataRequestStatus.executed)),
    );
  });

  group('list', () {
    test('admin and super admin manage, support reads', () async {
      final useCase = ListDataRequestsUseCase(repository, session);
      const params = ListDataRequestsParams(userId: 'user-1');
      expect(
        (await useCase(params))
            .getOrElse(() => throw StateError('no value'))
            .canManage,
        true,
      );
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      expect(
        (await useCase(params))
            .getOrElse(() => throw StateError('no value'))
            .canManage,
        false,
      );
    });

    test('a moderator is refused without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(_staff(AdminStaffRole.moderator));
      final result = await ListDataRequestsUseCase(repository, session)(
        const ListDataRequestsParams(userId: 'user-1'),
      );
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.list(any()));
    });
  });

  group('create', () {
    const params = CreateDataRequestParams(
      userId: 'user-1',
      kind: DataRequestKind.deletion,
      channel: DataRequestChannel.letter,
      note: '  Letter of 3 November  ',
    );

    test('sends the trimmed note and a received time', () async {
      final result = await CreateDataRequestUseCase(repository, session)(
        params,
      );
      expect(result.isRight(), isTrue);
      final sent =
          verify(() => repository.create(captureAny())).captured.single
              as CreateDataRequestParams;
      expect(sent.note, 'Letter of 3 November');
      expect(sent.receivedAt, isNotNull);
    });

    test('support and moderators are refused without a request', () async {
      for (final role in [AdminStaffRole.support, AdminStaffRole.moderator]) {
        when(() => session.currentStaff).thenReturn(_staff(role));
        final result = await CreateDataRequestUseCase(repository, session)(
          params,
        );
        expect(_code(result), 'FORBIDDEN');
      }
      verifyNever(() => repository.create(any()));
    });

    test('a note over 1000 characters is refused', () async {
      final result = await CreateDataRequestUseCase(repository, session)(
        CreateDataRequestParams(
          userId: 'user-1',
          kind: DataRequestKind.export,
          channel: DataRequestChannel.email,
          note: 'x' * 1001,
        ),
      );
      expect(_code(result), 'VALIDATION_ERROR');
      verifyNever(() => repository.create(any()));
    });
  });

  group('verify', () {
    test(
      'a code that is not six digits is refused before any request',
      () async {
        final useCase = VerifyDataRequestUseCase(repository, session);
        for (final code in ['12345', '1234567', '12a456', '']) {
          final result = await useCase(
            VerifyDataRequestParams(userId: 'u', requestId: 'r', code: code),
          );
          expect(_code(result), 'OTP_CODE_INVALID');
        }
        verifyNever(() => repository.verify(any()));
      },
    );

    test('six digits go to the server; support is refused', () async {
      final useCase = VerifyDataRequestUseCase(repository, session);
      const params = VerifyDataRequestParams(
        userId: 'u',
        requestId: 'r',
        code: ' 123456 ',
      );
      expect((await useCase(params)).isRight(), isTrue);
      verify(() => repository.verify(any())).called(1);
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      expect(_code(await useCase(params)), 'FORBIDDEN');
    });
  });

  test('execute is for admin and super admin only', () async {
    final useCase = ExecuteDataRequestUseCase(repository, session);
    const params = ExecuteDataRequestParams(userId: 'u', requestId: 'r');
    expect((await useCase(params)).isRight(), isTrue);
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));
    expect(_code(await useCase(params)), 'FORBIDDEN');
    when(() => session.currentStaff).thenReturn(null);
    expect(_code(await useCase(params)), 'UnauthorizedFailure');
  });
}
