import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';

final fixtureNow = DateTime.utc(2026, 11, 30, 10);

AdminUserSummary summary(
  String id, {
  String? name,
  String? last4 = '1234',
  AdminUserStatus status = AdminUserStatus.active,
}) => AdminUserSummary(
  userId: 'user-$id',
  displayName: name ?? 'Name $id',
  phoneLast4: last4,
  status: status,
  createdAt: fixtureNow.subtract(Duration(days: int.tryParse(id) ?? 1)),
);

UserSearchPage searchPage(
  List<AdminUserSummary> items, {
  int page = 1,
  int totalPages = 1,
  int? totalItems,
}) => UserSearchPage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: totalItems ?? items.length,
);

extension ErasedSummary on AdminUserSummary {
  /// The same account after erasure: no name, no phone.
  AdminUserSummary copyErased() => AdminUserSummary(
    userId: userId,
    displayName: null,
    phoneLast4: null,
    status: status,
    createdAt: createdAt,
  );
}
