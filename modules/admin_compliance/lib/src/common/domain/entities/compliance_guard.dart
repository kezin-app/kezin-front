import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// Who may change what in the compliance section (BRQ-13 4.2): the legal
/// documents and the configuration are read by every role and changed by
/// super admin and admin. The server stays the authority; the guard only
/// spares a request the role cannot make.
abstract final class ComplianceGuard {
  static const writers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

  /// Whether [role] changes legal documents and configuration.
  static bool canWrite(AdminStaffRole role) => writers.contains(role);

  /// The failure of [source] when nobody is signed in (unauthorized) or the
  /// role is not in [roles] (forbidden, without a request); null when the
  /// call may go on. [roles] defaults to [writers].
  static Failure? check(
    AdminStaffSessionContract session,
    String source, {
    Set<AdminStaffRole> roles = writers,
  }) {
    final staff = session.currentStaff;
    if (staff == null) return UnauthorizedFailure(source: source);
    if (!roles.contains(staff.role)) return LogFilterRules.forbidden(source);
    return null;
  }
}
