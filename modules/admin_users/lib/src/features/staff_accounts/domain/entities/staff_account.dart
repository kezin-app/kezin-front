import 'package:equatable/equatable.dart';
import 'package:shared/admin_navigation.dart';

/// Where a staff account stands (BRQ-13 4.7 staffAccount): invited (the setup
/// link was not used yet, or a new one was issued), active, locked after
/// failed sign-ins, or disabled. There is no MFA state (Q13).
enum StaffAccountState { invited, active, locked, disabled }

/// A staff account of the staff list (`AdminStaffAccount`). [isEmergency]
/// marks the emergency admin account of A17 and is shown in this list only.
final class StaffAccount extends Equatable {
  const StaffAccount({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.role,
    required this.isEmergency,
    required this.state,
    required this.createdAt,
    this.lastSignInAt,
  });

  final String userId;
  final String displayName;
  final String email;
  final AdminStaffRole role;
  final bool isEmergency;
  final StaffAccountState state;
  final DateTime? lastSignInAt;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    userId,
    displayName,
    email,
    role,
    isEmergency,
    state,
    lastSignInAt,
    createdAt,
  ];
}

/// One page of staff accounts for the signed-in super admin: [selfUserId] is
/// the member's own account, which cannot change its own role or be disabled.
final class OpenedStaffAccounts extends Equatable {
  const OpenedStaffAccounts({
    required this.accounts,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    required this.selfUserId,
  });

  final List<StaffAccount> accounts;
  final int page;
  final int totalPages;
  final int totalItems;
  final String selfUserId;

  @override
  List<Object?> get props => [
    accounts,
    page,
    totalPages,
    totalItems,
    selfUserId,
  ];
}

/// The one-time password setup link of a staff account (72 hours, D-10). It
/// is shown once and never stored.
final class StaffSetupLink extends Equatable {
  const StaffSetupLink({required this.url, required this.expiresAt});

  final String url;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [url, expiresAt];
}

/// A created account with its setup link.
final class StaffAccountCreated extends Equatable {
  const StaffAccountCreated({required this.account, required this.setupLink});

  final StaffAccount account;
  final StaffSetupLink setupLink;

  @override
  List<Object?> get props => [account, setupLink];
}
