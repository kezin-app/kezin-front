import 'package:admin_api/admin_api.dart' show StaffAccessTokenStore;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/staff_fixtures.dart';

void main() {
  late StaffAccessTokenStore tokenStore;
  late StaffSessionStore store;

  setUp(() {
    tokenStore = StaffAccessTokenStore();
    store = StaffSessionStore(tokenStore);
  });

  test('open keeps the token in the access token store and the staff', () {
    store.open(accessToken: 'access-1', staff: admin);

    expect(tokenStore.token, 'access-1');
    expect(store.staff, admin);
  });

  test('clear drops both', () {
    store
      ..open(accessToken: 'access-1', staff: admin)
      ..clear();

    expect(tokenStore.token, isNull);
    expect(store.staff, isNull);
  });

  test('changes emit the staff on open and null on clear', () {
    final changes = <StaffMember?>[];
    final subscription = store.changes.listen(changes.add);
    addTearDown(subscription.cancel);

    store
      ..open(accessToken: 'access-1', staff: admin)
      ..open(accessToken: 'access-2', staff: admin)
      ..clear()
      ..clear();

    expect(changes, [admin, null]);
  });

  test('clear keeps the end reason until a session opens', () {
    store
      ..open(accessToken: 'access-1', staff: admin)
      ..clear(endReason: StaffSessionEndReason.idle);
    expect(store.endReason, StaffSessionEndReason.idle);

    store.open(accessToken: 'access-2', staff: admin);
    expect(store.endReason, isNull);

    store
      ..clear(endReason: StaffSessionEndReason.revoked)
      ..clear();
    expect(store.endReason, isNull);
  });

  test('a member is equal by value', () {
    expect(
      admin,
      const StaffMember(
        userId: 'staff-admin',
        email: 'admin@example.test',
        displayName: 'Admin',
        role: AdminStaffRole.admin,
        isEmergency: false,
      ),
    );
  });
}
