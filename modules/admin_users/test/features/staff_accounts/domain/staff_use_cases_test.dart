import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/failures/staff_account_input_failure.dart';
import 'package:admin_users/src/features/staff_accounts/domain/repositories/staff_account_repository.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/apply_staff_account_action_use_case.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/create_staff_account_use_case.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/list_staff_accounts_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/staff_fixtures.dart';

class _MockRepository extends Mock implements StaffAccountRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'self',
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
      const CreateStaffAccountParams(
        email: 'a@b.c',
        displayName: 'Ab',
        role: AdminStaffRole.admin,
      ),
    );
    registerFallbackValue(
      const StaffAccountActionParams(
        kind: StaffAccountActionKind.disable,
        userId: 'u',
        reason: 'r',
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.superAdmin));
    when(
      () => repository.list(
        page: any(named: 'page'),
        selfUserId: any(named: 'selfUserId'),
      ),
    ).thenAnswer((_) async => Right(openedStaff([])));
    when(() => repository.create(any())).thenAnswer(
      (_) async => Right(
        StaffAccountCreated(account: staffOf('n'), setupLink: setupLink),
      ),
    );
    when(() => repository.apply(any())).thenAnswer(
      (_) async => const Right(StaffActionOutcome(revokedSessions: 1)),
    );
  });

  group('list', () {
    test('only the super admin lists staff, with their own id', () async {
      final useCase = ListStaffAccountsUseCase(repository, session);
      expect((await useCase(1)).isRight(), isTrue);
      verify(() => repository.list(page: 1, selfUserId: 'self')).called(1);
      for (final role in [
        AdminStaffRole.admin,
        AdminStaffRole.moderator,
        AdminStaffRole.support,
      ]) {
        when(() => session.currentStaff).thenReturn(_staff(role));
        expect(_code(await useCase(1)), 'FORBIDDEN');
      }
    });
  });

  group('create', () {
    test('trims, validates and sends', () async {
      final result = await CreateStaffAccountUseCase(repository, session)(
        const CreateStaffAccountParams(
          email: '  new@example.test ',
          displayName: ' New Member ',
          role: AdminStaffRole.moderator,
        ),
      );
      expect(result.isRight(), isTrue);
      final sent =
          verify(() => repository.create(captureAny())).captured.single
              as CreateStaffAccountParams;
      expect(sent.email, 'new@example.test');
      expect(sent.displayName, 'New Member');
    });

    test('a bad e-mail or name is refused before any request', () async {
      final useCase = CreateStaffAccountUseCase(repository, session);
      for (final (email, name, badEmail, badName) in [
        ('nope', 'Name', true, false),
        ('a@b', 'Name', true, false),
        ('a@b.kz', 'N', false, true),
        ('a@b.kz', 'x' * 41, false, true),
        ('', '', true, true),
      ]) {
        final result = await useCase(
          CreateStaffAccountParams(
            email: email,
            displayName: name,
            role: AdminStaffRole.admin,
          ),
        );
        final failure = result.fold((f) => f, (_) => null);
        expect(
          failure,
          isA<StaffAccountInputFailure>()
              .having((f) => f.invalidEmail, 'invalidEmail', badEmail)
              .having((f) => f.invalidName, 'invalidName', badName),
          reason: '$email / $name',
        );
      }
      verifyNever(() => repository.create(any()));
    });

    test('the emergency account needs the super admin role', () async {
      final useCase = CreateStaffAccountUseCase(repository, session);
      final refused = await useCase(
        const CreateStaffAccountParams(
          email: 'e@example.test',
          displayName: 'Emergency',
          role: AdminStaffRole.admin,
          isEmergency: true,
        ),
      );
      expect(_code(refused), 'ADMIN_STAFF_EMERGENCY_ROLE_INVALID');
      verifyNever(() => repository.create(any()));
      final allowed = await useCase(
        const CreateStaffAccountParams(
          email: 'e@example.test',
          displayName: 'Emergency',
          role: AdminStaffRole.superAdmin,
          isEmergency: true,
        ),
      );
      expect(allowed.isRight(), isTrue);
    });

    test('an admin cannot create staff', () async {
      when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));
      final result = await CreateStaffAccountUseCase(repository, session)(
        const CreateStaffAccountParams(
          email: 'e@example.test',
          displayName: 'Name',
          role: AdminStaffRole.support,
        ),
      );
      expect(_code(result), 'FORBIDDEN');
    });
  });

  group('actions', () {
    StaffAccountActionParams params(
      StaffAccountActionKind kind, {
      String userId = 'other',
      String reason = 'Left the team',
      AdminStaffRole? role,
    }) => StaffAccountActionParams(
      kind: kind,
      userId: userId,
      reason: reason,
      role: role,
    );

    test('every kind goes to the server with the trimmed reason', () async {
      final useCase = ApplyStaffAccountActionUseCase(repository, session);
      for (final kind in StaffAccountActionKind.values) {
        final result = await useCase(
          params(
            kind,
            reason: '  Left the team ',
            role: kind == StaffAccountActionKind.changeRole
                ? AdminStaffRole.admin
                : null,
          ),
        );
        expect(result.isRight(), isTrue, reason: kind.name);
      }
      final sent = verify(
        () => repository.apply(captureAny()),
      ).captured.cast<StaffAccountActionParams>();
      expect(sent, hasLength(StaffAccountActionKind.values.length));
      expect(sent.every((p) => p.reason == 'Left the team'), isTrue);
    });

    test("one's own role and account are never changed or disabled", () async {
      final useCase = ApplyStaffAccountActionUseCase(repository, session);
      for (final kind in [
        StaffAccountActionKind.changeRole,
        StaffAccountActionKind.disable,
      ]) {
        final result = await useCase(
          params(kind, userId: 'self', role: AdminStaffRole.admin),
        );
        expect(_code(result), 'ADMIN_STAFF_SELF_CHANGE_FORBIDDEN');
      }
      verifyNever(() => repository.apply(any()));
      // Signing oneself out or a new link is the server's to decide.
      expect(
        (await useCase(
          params(StaffAccountActionKind.revokeSessions, userId: 'self'),
        )).isRight(),
        isTrue,
      );
    });

    test('a short reason, a missing role or another role is refused', () async {
      final useCase = ApplyStaffAccountActionUseCase(repository, session);
      expect(
        _code(
          await useCase(params(StaffAccountActionKind.disable, reason: 'no')),
        ),
        'VALIDATION_ERROR',
      );
      expect(
        _code(await useCase(params(StaffAccountActionKind.changeRole))),
        'VALIDATION_ERROR',
      );
      when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));
      expect(
        _code(await useCase(params(StaffAccountActionKind.enable))),
        'FORBIDDEN',
      );
      verifyNever(() => repository.apply(any()));
    });
  });
}
