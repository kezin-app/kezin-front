import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:shared/admin_navigation.dart';

import 'user_fixtures.dart';

StaffAccount staffOf(
  String id, {
  AdminStaffRole role = AdminStaffRole.moderator,
  StaffAccountState state = StaffAccountState.active,
  bool emergency = false,
}) => StaffAccount(
  userId: id,
  displayName: 'Member $id',
  email: '$id@kezin.test',
  role: role,
  isEmergency: emergency,
  state: state,
  lastSignInAt: fixtureNow,
  createdAt: fixtureNow,
);

OpenedStaffAccounts openedStaff(List<StaffAccount> accounts) =>
    OpenedStaffAccounts(
      accounts: accounts,
      page: 1,
      totalPages: 1,
      totalItems: accounts.length,
      selfUserId: 'self',
    );

final setupLink = StaffSetupLink(
  url: 'https://admin.kezin.kz/setup?token=abc123',
  expiresAt: fixtureNow.add(const Duration(hours: 72)),
);
