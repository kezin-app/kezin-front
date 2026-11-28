import 'package:equatable/equatable.dart';

/// Staff roles of the Web Admin (BRQ-13 R11, Q-ADMIN-USERS-5).
enum AdminStaffRole { superAdmin, admin, moderator, support }

/// The signed-in staff member as other admin modules see it: enough to
/// greet the person and to hide what the role cannot do. The server stays
/// the authority on access (a `403` is a normal state).
final class AdminCurrentStaff extends Equatable {
  const AdminCurrentStaff({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String userId;
  final String email;
  final String displayName;
  final AdminStaffRole role;

  @override
  List<Object?> get props => [userId, email, displayName, role];
}

/// Read access to the staff session for admin modules (ADMIN-MODULES.md
/// §4). `admin_auth` owns the session and registers the implementation;
/// other modules depend on this contract only.
abstract interface class AdminStaffSessionContract {
  /// The signed-in staff member, or null while nobody is signed in.
  AdminCurrentStaff? get currentStaff;

  /// Emits the new [currentStaff] on every change (sign-in, refresh, end).
  Stream<AdminCurrentStaff?> get currentStaffChanges;
}
