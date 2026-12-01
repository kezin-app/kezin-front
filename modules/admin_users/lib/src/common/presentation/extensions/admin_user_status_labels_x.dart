import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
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
