import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/admin_navigation.dart';

/// What a super admin does to an existing staff account (BRQ-13 4.2, R11,
/// Q-ADMIN-USERS-4). Every action carries a reason for the log (R6).
enum StaffAccountActionKind {
  changeRole,
  disable,
  enable,
  revokeSessions,
  reissueSetupLink,
}

final class StaffAccountActionParams extends Equatable {
  const StaffAccountActionParams({
    required this.kind,
    required this.userId,
    required this.reason,
    this.role,
  });

  final StaffAccountActionKind kind;
  final String userId;
  final String reason;

  /// The new role of [StaffAccountActionKind.changeRole].
  final AdminStaffRole? role;

  @override
  List<Object?> get props => [kind, userId, reason, role];
}

/// What an action answered with: the changed account, the revoked-session
/// count, or a new setup link.
final class StaffActionOutcome extends Equatable {
  const StaffActionOutcome({
    this.account,
    this.revokedSessions,
    this.setupLink,
  });

  final StaffAccount? account;
  final int? revokedSessions;
  final StaffSetupLink? setupLink;

  @override
  List<Object?> get props => [account, revokedSessions, setupLink];
}
