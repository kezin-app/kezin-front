// Refresh loads on its own button (CLAUDE.md, Design: the progress of an
// action is the loading state of the button that started it; no separate
// bar or spinner for the same action). The first load, a search and a filter
// keep the list's own loading state and are not tested here.

import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/account_deletions/data/datasources/fake_account_deletion_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/data_requests/data/datasources/fake_data_request_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/staff_accounts/data/datasources/fake_staff_account_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_search/data/datasources/fake_user_search_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../helpers/pump_users_routes.dart';
import '../helpers/users_ui.dart';

const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

Future<void> _open(
  WidgetTester tester,
  String path, {
  AdminStaffRole role = AdminStaffRole.superAdmin,
}) async {
  await startUsersEnvironment(role);
  await pumpUsersRoutes(tester, path: path, navigate: false);
  await settleAdmin(tester);
}

Future<void> _openProfile(WidgetTester tester) async {
  final l10n = usersL10n(const Locale('en'));
  await _open(tester, '/home/users/profile/${FakeUserSeed.idOf(1)}');
  await tester.tap(
    find.widgetWithText(
      KezinChoiceChip,
      UserAccessReason.userSupport.label(l10n),
    ),
  );
  await tester.pump();
  await tapAndSettle(tester, buttonLabelled(l10n.profileReasonOpen));
}

void main() {
  final l10n = usersL10n(const Locale('en'));

  for (final failing in [false, true]) {
    final outcome = failing ? 'failure' : 'success';
    final failWith = failing ? _failure : null;

    testWidgets('user search: Refresh loads on its own button, $outcome', (
      tester,
    ) async {
      await _open(tester, '/home/users');
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.usersRefresh),
        operation: FakeUserSearchRemoteDataSource.searchOp,
        failWith: failWith,
      );
    });

    testWidgets('user profile: Refresh loads on its own button, $outcome', (
      tester,
    ) async {
      await _openProfile(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.profileRefresh),
        operation: FakeUserProfileRemoteDataSource.getOp,
        failWith: failWith,
      );
    });

    testWidgets('data requests: Refresh loads on its own button, $outcome', (
      tester,
    ) async {
      await _open(
        tester,
        '/home/users/profile/${FakeUserSeed.idOf(2)}/data-requests',
        role: AdminStaffRole.admin,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.usersRefresh),
        operation: FakeDataRequestRemoteDataSource.listOp,
        failWith: failWith,
      );
    });

    testWidgets(
      'account deletions: Refresh loads on its own button, $outcome',
      (
        tester,
      ) async {
        await _open(tester, '/home/users/deletions');
        await expectActionLoadsOnItsButton(
          tester,
          button: buttonLabelled(l10n.usersRefresh),
          operation: FakeAccountDeletionRemoteDataSource.listOp,
          failWith: failWith,
        );
      },
    );

    testWidgets('staff accounts: Refresh loads on its own button, $outcome', (
      tester,
    ) async {
      await _open(tester, '/home/users/staff');
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.usersRefresh),
        operation: FakeStaffAccountRemoteDataSource.listOp,
        failWith: failWith,
      );
    });
  }
}
