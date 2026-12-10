import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 9);
  const staff = AdminStaffRef(
    userId: 's',
    displayName: 'Admin A.',
    role: AdminUserRole.admin,
  );

  AdminAccountDeletion job(FakeUsersStore store, String id) =>
      store.deletions().firstWhere((j) => j.deletionId == id);

  test(
    'a hold makes a running deletion partially held, a release undoes it',
    () {
      final store = FakeUsersStore.withClock(() => now);
      final user = FakeUserSeed.idOf(10);
      expect(
        job(store, 'deletion-user').status,
        AdminAccountDeletionStatus.requested,
      );

      final hold = store.placeHold(user, 'Authority request', staff);
      final held = job(store, 'deletion-user');
      expect(held.status, AdminAccountDeletionStatus.partiallyHeld);
      expect(held.heldScopes.single.reason, 'Authority request');

      store.releaseHold(user, hold.holdId, staff);
      expect(
        job(store, 'deletion-user').status,
        AdminAccountDeletionStatus.requested,
      );
      expect(store.holdsOf(user).single.releasedAt, isNotNull);
    },
  );

  test('a completed job never shows as held', () {
    final store = FakeUsersStore.withClock(() => now)
      ..placeHold(FakeUserSeed.idOf(25), 'Authority request', staff);
    expect(
      job(store, 'deletion-done').status,
      AdminAccountDeletionStatus.completed,
    );
  });

  test('the server marks jobs due within two days', () {
    final store = FakeUsersStore.withClock(() => now);
    expect(job(store, 'deletion-overdue').dueSoon, isTrue);
    expect(job(store, 'deletion-user').dueSoon, isFalse);
  });

  test('a staff deletion started from a request shows in the list', () {
    final store = FakeUsersStore.withClock(() => now);
    final id = store.startDeletion(FakeUserSeed.idOf(5), '2026-12-22', staff);
    final started = job(store, id);
    expect(started.source, AdminAccountDeletionSource.staff);
    expect(started.status, AdminAccountDeletionStatus.signInBlocked);
  });
}
