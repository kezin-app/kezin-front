import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/entities/place_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/legal_hold_repository.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/place_legal_hold_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/release_legal_hold_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/user_fixtures.dart';

class _MockRepository extends Mock implements LegalHoldRepository {}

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
  final hold = UserLegalHold(
    holdId: 'h',
    reason: 'Authority request',
    placedAt: fixtureNow,
    placedBy: 'A',
  );

  setUpAll(() {
    registerFallbackValue(const PlaceLegalHoldParams(userId: 'u', reason: 'r'));
    registerFallbackValue(
      const ReleaseLegalHoldParams(userId: 'u', holdId: 'h', reason: 'r'),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(() => repository.place(any())).thenAnswer((_) async => Right(hold));
    when(() => repository.release(any())).thenAnswer((_) async => Right(hold));
  });

  test('a moderator places a hold with the trimmed reason', () async {
    final result = await PlaceLegalHoldUseCase(repository, session)(
      const PlaceLegalHoldParams(userId: 'u', reason: '  Authority request '),
    );
    expect(result.isRight(), isTrue);
    final sent =
        verify(() => repository.place(captureAny())).captured.single
            as PlaceLegalHoldParams;
    expect(sent.reason, 'Authority request');
  });

  test('a hold reason of under 5 or over 500 characters is refused', () async {
    final useCase = PlaceLegalHoldUseCase(repository, session);
    for (final reason in ['abcd', '   ab ', 'x' * 501]) {
      final result = await useCase(
        PlaceLegalHoldParams(userId: 'u', reason: reason),
      );
      expect(_code(result), 'VALIDATION_ERROR');
    }
    verifyNever(() => repository.place(any()));
  });

  test('support places and releases nothing', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));
    expect(
      _code(
        await PlaceLegalHoldUseCase(repository, session)(
          const PlaceLegalHoldParams(userId: 'u', reason: 'Authority request'),
        ),
      ),
      'FORBIDDEN',
    );
    expect(
      _code(
        await ReleaseLegalHoldUseCase(repository, session)(
          const ReleaseLegalHoldParams(
            userId: 'u',
            holdId: 'h',
            reason: 'Matter closed',
          ),
        ),
      ),
      'FORBIDDEN',
    );
    verifyNever(() => repository.place(any()));
    verifyNever(() => repository.release(any()));
  });

  test('release needs a reason of 5 to 1000 characters', () async {
    final useCase = ReleaseLegalHoldUseCase(repository, session);
    expect(
      _code(
        await useCase(
          const ReleaseLegalHoldParams(userId: 'u', holdId: 'h', reason: 'no'),
        ),
      ),
      'VALIDATION_ERROR',
    );
    expect(
      (await useCase(
        const ReleaseLegalHoldParams(
          userId: 'u',
          holdId: 'h',
          reason: 'Matter closed',
        ),
      )).isRight(),
      isTrue,
    );
  });
}
