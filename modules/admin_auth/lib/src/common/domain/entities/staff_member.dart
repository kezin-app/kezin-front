import 'package:admin_auth/src/common/domain/entities/staff_role.dart';
import 'package:equatable/equatable.dart';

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
  final StaffRole role;
  final bool isEmergency;

  @override
  List<Object?> get props => [userId, email, displayName, role, isEmergency];
}
