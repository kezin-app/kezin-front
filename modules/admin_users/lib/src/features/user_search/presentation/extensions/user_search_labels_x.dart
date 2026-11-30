import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';

extension AdminUserStatusLabelX on AdminUserStatus {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    AdminUserStatus.active => l10n.usersStatusActive,
    AdminUserStatus.suspended => l10n.usersStatusSuspended,
    AdminUserStatus.banned => l10n.usersStatusBanned,
    AdminUserStatus.deletionRequested => l10n.usersStatusDeletionRequested,
    AdminUserStatus.deleted => l10n.usersStatusDeleted,
  };

  /// The tone of the status label (UX-DR12): an active account is Success,
  /// a suspended or banned one Warning, a deleted one Error and a deletion
  /// request Info. The icon repeats the tone, so color is never the only
  /// signal.
  KezinStatusTone get tone => switch (this) {
    AdminUserStatus.active => KezinStatusTone.success,
    AdminUserStatus.suspended ||
    AdminUserStatus.banned => KezinStatusTone.warning,
    AdminUserStatus.deleted => KezinStatusTone.error,
    AdminUserStatus.deletionRequested => KezinStatusTone.info,
  };

  KezinIcons get icon => switch (tone) {
    KezinStatusTone.success => KezinIcons.statusSuccess,
    KezinStatusTone.warning => KezinIcons.warning,
    KezinStatusTone.error => KezinIcons.error,
    _ => KezinIcons.info,
  };
}

extension UserSearchByLabelX on UserSearchBy {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    UserSearchBy.auto => l10n.usersSearchByAuto,
    UserSearchBy.phone => l10n.usersSearchByPhone,
    UserSearchBy.displayName => l10n.usersSearchByDisplayName,
    UserSearchBy.userId => l10n.usersSearchByUserId,
    UserSearchBy.eventId => l10n.usersSearchByEventId,
  };
}

extension UserStatusFilterLabelX on UserStatusFilter {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    UserStatusFilter.all => l10n.usersFilterStatusAll,
    UserStatusFilter.active => l10n.usersFilterStatusActive,
    UserStatusFilter.blocked => l10n.usersFilterStatusBlocked,
  };
}

/// What the server's stable error codes of the user search say to staff
/// (never the message text of the server).
extension UserSearchFailureTextX on Failure {
  String? get userSearchErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// The text of a refused search, or null for another failure.
  String? searchRefusalText(AdminUsersLocalizations l10n) =>
      userSearchErrorCode == 'SEARCH_QUERY_INVALID'
      ? l10n.usersErrorSearchInvalid
      : null;
}
