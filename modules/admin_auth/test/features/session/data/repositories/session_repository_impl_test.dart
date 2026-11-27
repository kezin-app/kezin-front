import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/features/session/data/repositories/session_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockStaffSessionStore extends Mock implements StaffSessionStore {}

void main() {
  late _MockStaffSessionStore store;
  late SessionRepositoryImpl repository;

  setUp(() {
    store = _MockStaffSessionStore();
    repository = SessionRepositoryImpl(store);
  });

  test('reads the staff of the open session', () {
    when(() => store.staff).thenReturn(admin);
    expect(repository.currentStaff(), admin);

    when(() => store.staff).thenReturn(null);
    expect(repository.currentStaff(), isNull);
  });

  test('sign-out clears the session', () async {
    await repository.signOut();
    verify(() => store.clear()).called(1);
  });
}
