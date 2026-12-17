import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/features/staff_session/data/adapters/admin_staff_session_reader.dart';
import 'package:admin_auth/src/features/staff_session/data/adapters/staff_session_renewal_adapter.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/renew_staff_session_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockRenew extends Mock implements RenewStaffSessionUseCase {}

void main() {
  setUpAll(
    () => registerFallbackValue(
      const RenewStaffSessionParams(sentToken: null, errorCode: null),
    ),
  );

  test('the renewal adapter answers with the use case', () async {
    final renew = _MockRenew();
    when(() => renew(any())).thenAnswer((_) async => const Right(true));

    final renewed = await StaffSessionRenewalAdapter(
      renew,
    ).renewAfterUnauthorized(sentToken: 'access-1', errorCode: 'TOKEN_EXPIRED');

    expect(renewed, isTrue);
    final params =
        verify(() => renew(captureAny())).captured.single
            as RenewStaffSessionParams;
    expect(params.sentToken, 'access-1');
    expect(params.errorCode, 'TOKEN_EXPIRED');
  });

  test('the reader shows the store as the shared contract', () async {
    final store = StaffSessionStore(api.StaffAccessTokenStore());
    final reader = AdminStaffSessionReader(store);
    const expected = AdminCurrentStaff(
      userId: 'staff-admin',
      email: 'admin@example.test',
      displayName: 'Admin',
      role: AdminStaffRole.admin,
    );
    final changes = expectLater(
      reader.currentStaffChanges,
      emitsInOrder([expected, null]),
    );

    expect(reader.currentStaff, isNull);
    store.open(accessToken: 'access-1', staff: admin);
    expect(reader.currentStaff, expected);
    store.clear();

    await changes;
  });
}
