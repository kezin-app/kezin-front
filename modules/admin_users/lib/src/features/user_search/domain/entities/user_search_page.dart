import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:equatable/equatable.dart';

/// One page of matching accounts in the server's order.
final class UserSearchPage extends Equatable {
  const UserSearchPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<AdminUserSummary> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}
