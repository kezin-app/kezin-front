import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:core/core.dart';

abstract class AccountDeletionRepository {
  /// `admin_users_list_account_deletions`, by due date, earliest first; 1-based
  /// [page].
  FutureEither<AccountDeletionPage> list({required int page});
}
