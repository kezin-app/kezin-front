import 'package:equatable/equatable.dart';
import 'package:shared/admin_navigation.dart';

final class CreateStaffAccountParams extends Equatable {
  const CreateStaffAccountParams({
    required this.email,
    required this.displayName,
    required this.role,
    this.isEmergency = false,
  });

  final String email;
  final String displayName;
  final AdminStaffRole role;

  /// The emergency admin account (A17); only with the super admin role.
  final bool isEmergency;

  @override
  List<Object?> get props => [email, displayName, role, isEmergency];
}
