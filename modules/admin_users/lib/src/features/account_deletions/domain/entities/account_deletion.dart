import 'package:equatable/equatable.dart';

/// Where a deletion job stands (BRQ-13 4.6 Deletion job).
enum AccountDeletionStatus {
  requested,
  signInBlocked,
  completed,
  partiallyHeld,
}

/// Who started the job.
enum AccountDeletionSource { user, staff }

/// Why the account is deleted.
enum AccountDeletionReason {
  userRequest,
  consentWithdrawn,
  dataSubjectRequest,
  underAge,
}

/// The part of the data a legal hold or an open complaint keeps out of
/// erasure (BRQ-13 A11, AC9).
final class HeldScope extends Equatable {
  const HeldScope({required this.scope, required this.reason, this.caseId});

  final String scope;
  final String reason;
  final String? caseId;

  @override
  List<Object?> get props => [scope, reason, caseId];
}

/// One deletion job of the monitor. [dueOn] and [dueSoon] are the server's:
/// the 15-working-day deadline and "within two working days" are never
/// computed on the client (BRQ-13 R8, NFR-11).
final class AccountDeletion extends Equatable {
  const AccountDeletion({
    required this.deletionId,
    required this.userId,
    required this.source,
    required this.reason,
    required this.status,
    required this.requestedAt,
    required this.dueOn,
    required this.dueSoon,
    required this.heldScopes,
    this.signInBlockedAt,
    this.completedAt,
  });

  final String deletionId;
  final String userId;
  final AccountDeletionSource source;
  final AccountDeletionReason reason;
  final AccountDeletionStatus status;
  final DateTime requestedAt;
  final DateTime? signInBlockedAt;
  final DateTime? completedAt;
  final String dueOn;
  final bool dueSoon;
  final List<HeldScope> heldScopes;

  @override
  List<Object?> get props => [
    deletionId,
    userId,
    source,
    reason,
    status,
    requestedAt,
    signInBlockedAt,
    completedAt,
    dueOn,
    dueSoon,
    heldScopes,
  ];
}

final class AccountDeletionPage extends Equatable {
  const AccountDeletionPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<AccountDeletion> items;
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}
