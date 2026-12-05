import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:shared/admin_navigation.dart';

/// Works out where an alert leads for a role (BRQ-13 A2, A13, A14, A17).
///
/// An alert leads to the queue item (case or case group), the age reviews,
/// the incident or the counter of users from Kazakhstan. A section the role
/// cannot open gives no link: the alert is shown without one. The server
/// stays the authority on access.
abstract final class StaffAlertLinks {
  static StaffAlertLink? resolve(StaffAlert alert, AdminStaffRole role) {
    final link = _target(alert);
    if (link == null) return null;
    return _section(link).isAvailableTo(role) && _roleMayOpen(link, role)
        ? link
        : null;
  }

  static StaffAlertLink? _target(StaffAlert alert) {
    if (alert.type == StaffAlertType.ageReviewQueued) {
      return StaffAlertLink.ageReviews;
    }
    final objectId = alert.objectId;
    final hasObject = objectId != null && objectId.isNotEmpty;
    return switch (alert.objectType) {
      StaffAlertObjectType.caseItem when hasObject => StaffAlertLink.caseItem,
      StaffAlertObjectType.caseGroup when hasObject => StaffAlertLink.caseGroup,
      StaffAlertObjectType.incident when hasObject => StaffAlertLink.incident,
      StaffAlertObjectType.user when hasObject => StaffAlertLink.user,
      StaffAlertObjectType.kzUserCount => StaffAlertLink.userCount,
      _ => null,
    };
  }

  /// The incidents sit in the compliance section, which every role sees;
  /// only admin and super admin may open them (BRQ-13 4.2).
  static bool _roleMayOpen(StaffAlertLink link, AdminStaffRole role) =>
      link != StaffAlertLink.incident ||
      role == AdminStaffRole.superAdmin ||
      role == AdminStaffRole.admin;

  static AdminSection _section(StaffAlertLink link) => switch (link) {
    StaffAlertLink.caseItem ||
    StaffAlertLink.caseGroup ||
    StaffAlertLink.ageReviews => AdminSection.moderation,
    StaffAlertLink.incident => AdminSection.compliance,
    StaffAlertLink.user => AdminSection.users,
    StaffAlertLink.userCount => AdminSection.metrics,
  };
}
