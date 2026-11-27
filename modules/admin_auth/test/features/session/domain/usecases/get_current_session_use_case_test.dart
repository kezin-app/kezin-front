import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  late _MockSessionRepository repository;

  setUp(() => repository = _MockSessionRepository());

  test('returns the signed-in staff', () async {
    when(() => repository.currentStaff()).thenReturn(admin);

    expect(
      await GetCurrentSessionUseCase(repository)(const NoParams()),
      const Right<Failure, StaffMember?>(admin),
    );
  });

  test('returns null without a session', () async {
    when(() => repository.currentStaff()).thenReturn(null);

    expect(
      await GetCurrentSessionUseCase(repository)(const NoParams()),
      const Right<Failure, StaffMember?>(null),
    );
  });
}
