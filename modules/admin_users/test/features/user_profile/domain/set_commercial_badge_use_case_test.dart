import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/commercial_badge_repository.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/set_commercial_badge_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockRepository extends Mock implements CommercialBadgeRepository {}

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
    registerFallbackValue(
      const CommercialBadgeParams(userId: 'u', isCommercial: true, reason: 'r'),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(() => repository.set(any())).thenAnswer(
      (_) async => const Right(CommercialBadge(isCommercial: true)),
    );
  });

  test('a moderator sets and clears the badge with a trimmed reason', () async {
    final useCase = SetCommercialBadgeUseCase(repository, session);
    for (final set in [true, false]) {
      final result = await useCase(
        CommercialBadgeParams(
          userId: 'u',
          isCommercial: set,
          reason: '  Charges for tickets  ',
        ),
      );
      expect(result.isRight(), isTrue);
    }
    final sent = verify(() => repository.set(captureAny())).captured
        .cast<CommercialBadgeParams>();
    expect(sent.map((p) => p.isCommercial), [true, false]);
    expect(sent.every((p) => p.reason == 'Charges for tickets'), isTrue);
  });

  test('a short or long reason is refused before any request', () async {
    final useCase = SetCommercialBadgeUseCase(repository, session);
    for (final reason in ['abcd', '  ', 'x' * 1001]) {
      final result = await useCase(
        CommercialBadgeParams(
          userId: 'u',
          isCommercial: true,
          reason: reason,
        ),
      );
      expect(_code(result), 'VALIDATION_ERROR');
    }
    verifyNever(() => repository.set(any()));
  });

  test('support is refused without a request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));
    final result = await SetCommercialBadgeUseCase(repository, session)(
      const CommercialBadgeParams(
        userId: 'u',
        isCommercial: true,
        reason: 'Charges for tickets',
      ),
    );
    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => repository.set(any()));
  });
}
