import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/data/mappers/admin_user_status_mapper.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';

extension UserSearchPageMapper on AdminUserPageResponse {
  UserSearchPage toEntity() => UserSearchPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}

extension AdminUserListItemMapper on AdminUserListItem {
  AdminUserSummary toEntity() => AdminUserSummary(
    userId: userId,
    displayName: displayName,
    phoneLast4: phoneLast4,
    status: status.toEntity(),
    createdAt: createdAt,
  );
}

extension UserSearchByApiMapper on UserSearchBy {
  AdminUsersListUsersSearchBy toApi() => switch (this) {
    UserSearchBy.auto => AdminUsersListUsersSearchBy.auto,
    UserSearchBy.phone => AdminUsersListUsersSearchBy.phone,
    UserSearchBy.displayName => AdminUsersListUsersSearchBy.displayName,
    UserSearchBy.userId => AdminUsersListUsersSearchBy.userId,
    UserSearchBy.eventId => AdminUsersListUsersSearchBy.eventId,
  };
}
