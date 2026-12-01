import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:core/core.dart';

abstract class StaffAccountRepository {
  /// `admin_users_list_staff_accounts`, newest first.
  FutureEither<OpenedStaffAccounts> list({
    required int page,
    required String selfUserId,
  });

  /// `admin_users_create_staff_account`.
  FutureEither<StaffAccountCreated> create(CreateStaffAccountParams params);

  /// One of `admin_users_change_staff_role`, `_disable_staff_account`,
  /// `_enable_staff_account`, `_revoke_staff_sessions` and
  /// `_reissue_staff_setup_link`.
  FutureEither<StaffActionOutcome> apply(StaffAccountActionParams params);
}
