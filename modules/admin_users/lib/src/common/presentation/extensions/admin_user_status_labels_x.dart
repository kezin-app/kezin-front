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
  DsStatusTone get tone => switch (this) {
    AdminUserStatus.active => DsStatusTone.success,
    AdminUserStatus.suspended || AdminUserStatus.banned => DsStatusTone.warning,
    AdminUserStatus.deleted => DsStatusTone.error,
    AdminUserStatus.deletionRequested => DsStatusTone.info,
  };

  DsIcons get icon => switch (tone) {
    DsStatusTone.success => DsIcons.statusSuccess,
    DsStatusTone.warning => DsIcons.warning,
    DsStatusTone.error => DsIcons.error,
    _ => DsIcons.info,
  };
}
