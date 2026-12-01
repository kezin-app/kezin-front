import 'package:admin_api/admin_api.dart';

/// The query of `admin_users_list_users` in the generated client's types.
class UserSearchRemoteRequest {
  const UserSearchRemoteRequest({
    required this.pageNumber,
    required this.limit,
    required this.sortKey,
    required this.sortingMethod,
    required this.searchBy,
    this.q,
    this.status,
  });

  final int pageNumber;
  final int limit;
  final String sortKey;
  final AdminUsersListAccountDeletionsSortingMethod sortingMethod;
  final AdminUsersListUsersSearchBy searchBy;
  final String? q;
  final List<AccountStatus>? status;
}
