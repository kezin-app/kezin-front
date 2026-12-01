import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';

extension AccountDeletionMapper on AdminAccountDeletion {
  AccountDeletion toEntity() => AccountDeletion(
    deletionId: deletionId,
    userId: userId,
    source: switch (source) {
      AdminAccountDeletionSource.user => AccountDeletionSource.user,
      AdminAccountDeletionSource.staff => AccountDeletionSource.staff,
    },
    reason: switch (reason) {
      AdminAccountDeletionReason.userRequest =>
        AccountDeletionReason.userRequest,
      AdminAccountDeletionReason.consentWithdrawn =>
        AccountDeletionReason.consentWithdrawn,
      AdminAccountDeletionReason.dataSubjectRequest =>
        AccountDeletionReason.dataSubjectRequest,
      AdminAccountDeletionReason.underAge => AccountDeletionReason.underAge,
    },
    status: switch (status) {
      AdminAccountDeletionStatus.requested => AccountDeletionStatus.requested,
      AdminAccountDeletionStatus.signInBlocked =>
        AccountDeletionStatus.signInBlocked,
      AdminAccountDeletionStatus.completed => AccountDeletionStatus.completed,
      AdminAccountDeletionStatus.partiallyHeld =>
        AccountDeletionStatus.partiallyHeld,
    },
    requestedAt: requestedAt,
    signInBlockedAt: signInBlockedAt,
    completedAt: completedAt,
    dueOn: dueOn,
    dueSoon: dueSoon,
    heldScopes: [
      for (final held in heldScopes)
        HeldScope(scope: held.scope, reason: held.reason, caseId: held.caseId),
    ],
  );
}
