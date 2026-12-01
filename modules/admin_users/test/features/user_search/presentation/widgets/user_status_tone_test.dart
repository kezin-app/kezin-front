import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/presentation/extensions/user_search_labels_x.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/user_status_chip.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_users.dart';

void main() {
  test('maps every status to a tone and an icon (UX-DR12)', () {
    expect(AdminUserStatus.active.tone, KezinStatusTone.success);
    expect(AdminUserStatus.suspended.tone, KezinStatusTone.warning);
    expect(AdminUserStatus.banned.tone, KezinStatusTone.warning);
    expect(AdminUserStatus.deleted.tone, KezinStatusTone.error);
    expect(AdminUserStatus.deletionRequested.tone, KezinStatusTone.info);
    expect(AdminUserStatus.active.icon, KezinIcons.statusSuccess);
    expect(AdminUserStatus.suspended.icon, KezinIcons.warning);
    expect(AdminUserStatus.deleted.icon, KezinIcons.error);
    expect(AdminUserStatus.deletionRequested.icon, KezinIcons.info);
  });

  test('only suspended and banned are blocked', () {
    expect(
      AdminUserStatus.values.where((s) => s.isBlocked),
      [AdminUserStatus.suspended, AdminUserStatus.banned],
    );
  });

  testWidgets('the chip passes the label, tone and icon to the label', (
    tester,
  ) async {
    const expected = {
      AdminUserStatus.active: 'Active',
      AdminUserStatus.suspended: 'Suspended',
      AdminUserStatus.banned: 'Banned',
      AdminUserStatus.deletionRequested: 'Deletion requested',
      AdminUserStatus.deleted: 'Deleted',
    };
    for (final entry in expected.entries) {
      await pumpUsers(tester, UserStatusChip(status: entry.key));

      final label = tester.widget<KezinStatusLabel>(
        find.byType(KezinStatusLabel),
      );
      expect(label.label, entry.value);
      expect(label.tone, entry.key.tone);
      expect(label.icon, entry.key.icon);
    }
  });
}
