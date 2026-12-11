import 'package:equatable/equatable.dart';
import 'package:shared/admin_navigation.dart';

/// The signed-in staff member. [isEmergency] marks the emergency admin
/// account (BRQ-13 A17); the shell shows no marker for it.
class StaffMember extends Equatable {
  const StaffMember({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isEmergency,
  });

  final String userId;
  final String email;
  final String displayName;
  final AdminStaffRole role;
  final bool isEmergency;

  /// This staff member as the other admin modules and the shell see them.
  AdminCurrentStaff toCurrentStaff() => AdminCurrentStaff(
    userId: userId,
    email: email,
    displayName: displayName,
    role: role,
  );

  @override
  List<Object?> get props => [userId, email, displayName, role, isEmergency];
}
