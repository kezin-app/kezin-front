import 'package:equatable/equatable.dart';
import 'package:shared/admin_navigation.dart';

/// Who acted: a staff member or the system itself (`AdminAuditActor`).
enum LogActorKind { staff, system }

/// The actor of a log entry. [isEmergency] marks the emergency admin account
/// (BRQ-13 A17, AC13). The name is the server's; a deleted account has none.
final class LogActor extends Equatable {
  const LogActor({
    required this.kind,
    this.userId,
    this.displayName,
    this.role,
    this.isEmergency = false,
  });

  final LogActorKind kind;
  final String? userId;
  final String? displayName;
  final AdminStaffRole? role;
  final bool isEmergency;

  @override
  List<Object?> get props => [kind, userId, displayName, role, isEmergency];
}
