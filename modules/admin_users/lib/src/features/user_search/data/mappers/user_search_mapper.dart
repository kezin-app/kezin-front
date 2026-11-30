import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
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

extension AccountStatusMapper on AccountStatus {
  AdminUserStatus toEntity() => switch (this) {
    AccountStatus.active => AdminUserStatus.active,
    AccountStatus.suspended => AdminUserStatus.suspended,
    AccountStatus.banned => AdminUserStatus.banned,
    AccountStatus.deletionRequested => AdminUserStatus.deletionRequested,
    AccountStatus.deleted => AdminUserStatus.deleted,
  };
}

extension AdminUserStatusApiMapper on AdminUserStatus {
  AccountStatus toApi() => switch (this) {
    AdminUserStatus.active => AccountStatus.active,
    AdminUserStatus.suspended => AccountStatus.suspended,
    AdminUserStatus.banned => AccountStatus.banned,
    AdminUserStatus.deletionRequested => AccountStatus.deletionRequested,
    AdminUserStatus.deleted => AccountStatus.deleted,
  };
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
