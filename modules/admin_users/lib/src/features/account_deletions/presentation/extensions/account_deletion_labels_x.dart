import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:design_system/design_system.dart';

extension AccountDeletionStatusLabelX on AccountDeletionStatus {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    AccountDeletionStatus.requested => l10n.deletionStatusRequested,
    AccountDeletionStatus.signInBlocked => l10n.deletionStatusSignInBlocked,
    AccountDeletionStatus.completed => l10n.deletionStatusCompleted,
    AccountDeletionStatus.partiallyHeld => l10n.deletionStatusPartiallyHeld,
  };

  KezinStatusTone get tone => switch (this) {
    AccountDeletionStatus.requested => KezinStatusTone.info,
    AccountDeletionStatus.signInBlocked => KezinStatusTone.warning,
    AccountDeletionStatus.completed => KezinStatusTone.success,
    AccountDeletionStatus.partiallyHeld => KezinStatusTone.warning,
  };
}

extension AccountDeletionSourceLabelX on AccountDeletionSource {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    AccountDeletionSource.user => l10n.deletionSourceUser,
    AccountDeletionSource.staff => l10n.deletionSourceStaff,
  };
}

extension AccountDeletionReasonLabelX on AccountDeletionReason {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    AccountDeletionReason.userRequest => l10n.deletionReasonUserRequest,
    AccountDeletionReason.consentWithdrawn =>
      l10n.deletionReasonConsentWithdrawn,
    AccountDeletionReason.dataSubjectRequest =>
      l10n.deletionReasonDataSubjectRequest,
    AccountDeletionReason.underAge => l10n.deletionReasonUnderAge,
  };
}
