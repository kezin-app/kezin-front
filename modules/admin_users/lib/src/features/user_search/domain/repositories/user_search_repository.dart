import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';
import 'package:core/core.dart';

abstract class UserSearchRepository {
  /// `admin_users_list_users`, newest accounts first. [text] is already
  /// checked and normalized (null lists everyone). Fails with a core
  /// `Failure`; a `403` is `Failure.isForbidden`.
  FutureEither<UserSearchPage> search({
    required int page,
    String? text,
    UserSearchBy searchBy = UserSearchBy.auto,
    List<AdminUserStatus> statuses = const [],
  });
}
