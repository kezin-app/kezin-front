import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/common/domain/entities/log_actor.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

extension StaffRoleLabelX on AdminStaffRole {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    AdminStaffRole.superAdmin => l10n.complianceRoleSuperAdmin,
    AdminStaffRole.admin => l10n.complianceRoleAdmin,
    AdminStaffRole.moderator => l10n.complianceRoleModerator,
    AdminStaffRole.support => l10n.complianceRoleSupport,
  };
}

extension LogActorLabelX on LogActor {
  /// The name alone: "System", the display name, or the role of a deleted
  /// account.
  String name(AdminComplianceLocalizations l10n) {
    final name = displayName;
    return kind == LogActorKind.system || name == null ? label(l10n) : name;
  }

  /// The role as a second line under [name], or null when [name] already
  /// says all there is.
  String? roleUnderName(AdminComplianceLocalizations l10n) =>
      kind == LogActorKind.system || displayName == null
      ? null
      : role?.label(l10n);

  /// "Name, Role", "System", or the role alone for a deleted account.
  String label(AdminComplianceLocalizations l10n) {
    if (kind == LogActorKind.system) return l10n.complianceActorSystem;
    final name = displayName;
    final roleLabel = role?.label(l10n);
    if (name != null && roleLabel != null) return '$name, $roleLabel';
    return name ?? roleLabel ?? l10n.complianceActorUnknown;
  }
}

/// What the server's stable error codes and statuses say to staff.
extension ComplianceFailureX on Failure {
  /// The server's stable error code, or null.
  String? get complianceErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// The text of a failure of a log or a list: the code's own message where
  /// one exists, else the generic one.
  String complianceMessage(AdminComplianceLocalizations l10n) {
    if (details?.statusCode == 403) return l10n.complianceErrorForbidden;
    if (this is NoConnectionFailure) return l10n.complianceOfflineTitle;
    return switch (complianceErrorCode) {
      'VALIDATION_ERROR' => l10n.complianceErrorValidation,
      'AUDIT_ENTRY_NOT_FOUND' => l10n.complianceErrorEntryNotFound,
      _ => l10n.complianceErrorDescription,
    };
  }
}
