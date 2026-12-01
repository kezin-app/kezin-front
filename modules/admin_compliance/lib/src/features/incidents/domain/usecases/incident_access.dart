import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// Who may use the incident operations (BRQ-13 4.2, S5): super admin and
/// admin only. The server stays the authority.
abstract final class IncidentAccess {
  static const roles = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

  /// A failure for a role that may not use the incidents or nobody signed in;
  /// null when [staff] may.
  static Failure? refusal(AdminCurrentStaff? staff, String source) {
    if (staff == null) return UnauthorizedFailure(source: source);
    if (!roles.contains(staff.role)) return LogFilterRules.forbidden(source);
    return null;
  }

  /// A failure with the status and stable code the server would give, for a
  /// request the client refuses before sending it.
  static Failure refused(String source, int statusCode, String errorCode) =>
      AdminApiFailure(
        source: source,
        statusCode: statusCode,
        errorCode: errorCode,
        details: FailureDetails(statusCode: statusCode),
      );
}
