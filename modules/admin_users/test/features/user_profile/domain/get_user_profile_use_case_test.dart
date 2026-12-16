import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/user_profile_repository.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/profile_fixtures.dart';

class _MockRepository extends Mock implements UserProfileRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 's',
  email: 's@example.test',
  displayName: 'S',
  role: role,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late GetUserProfileUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = GetUserProfileUseCase(repository, session);
    registerFallbackValue(UserAccessReason.caseReview);
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => repository.getProfile(
        userId: any(named: 'userId'),
        accessReason: any(named: 'accessReason'),
        caseId: any(named: 'caseId'),
      ),
    ).thenAnswer((_) async => Right(profileOf(UserPrivacyLevel.basic)));
  });

  test('nobody signed in fails as unauthorized without a request', () async {
    when(() => session.currentStaff).thenReturn(null);
    final result = await useCase(
      const UserProfileRequest(
        userId: 'u',
        accessReason: UserAccessReason.userSupport,
      ),
    );
    expect(
      result.swap().getOrElse(() => throw StateError('x')),
      isA<UnauthorizedFailure>(),
    );
    verifyNever(
      () => repository.getProfile(
        userId: any(named: 'userId'),
        accessReason: any(named: 'accessReason'),
        caseId: any(named: 'caseId'),
      ),
    );
  });

  test('without a case and a reason nothing is requested', () async {
    final result = await useCase(const UserProfileRequest(userId: 'u'));
    final failure = result.swap().getOrElse(() => throw StateError('x'));
    expect((failure as AdminApiFailure).errorCode, 'VALIDATION_ERROR');
    verifyNever(
      () => repository.getProfile(
        userId: any(named: 'userId'),
        accessReason: any(named: 'accessReason'),
        caseId: any(named: 'caseId'),
      ),
    );
  });

  test(
    'from a case the reason is case review and the case id is sent',
    () async {
      await useCase(
        const UserProfileRequest(
          userId: 'u',
          caseId: 'c-1',
          accessReason: UserAccessReason.userSupport,
        ),
      );
      verify(
        () => repository.getProfile(
          userId: 'u',
          accessReason: UserAccessReason.caseReview,
          caseId: 'c-1',
        ),
      ).called(1);
    },
  );

  test('the chosen reason is sent without a case id', () async {
    await useCase(
      const UserProfileRequest(
        userId: 'u',
        accessReason: UserAccessReason.authorityRequest,
      ),
    );
    verify(
      () => repository.getProfile(
        userId: 'u',
        accessReason: UserAccessReason.authorityRequest,
      ),
    ).called(1);
  });

  test('only support has no moderation action', () async {
    const request = UserProfileRequest(
      userId: 'u',
      accessReason: UserAccessReason.userSupport,
    );
    for (final role in AdminStaffRole.values) {
      when(() => session.currentStaff).thenReturn(_staff(role));
      final opened = (await useCase(request)).getOrElse(
        () => throw StateError('x'),
      );
      expect(
        opened.canApplyAction,
        role != AdminStaffRole.support,
        reason: '$role',
      );
    }
  });

  test('a 403 of the server is the failure, not a crash', () async {
    when(
      () => repository.getProfile(
        userId: any(named: 'userId'),
        accessReason: any(named: 'accessReason'),
        caseId: any(named: 'caseId'),
      ),
    ).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 's',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    final result = await useCase(
      const UserProfileRequest(
        userId: 'u',
        accessReason: UserAccessReason.userSupport,
      ),
    );
    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('x')).isForbidden,
      isTrue,
    );
  });
}
