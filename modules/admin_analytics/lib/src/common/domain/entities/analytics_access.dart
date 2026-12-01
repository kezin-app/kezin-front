import 'package:equatable/equatable.dart';
import 'package:shared/admin_navigation.dart';

/// What the signed-in role may do in the metrics section (BRQ-13 4.2, R11;
/// Q-ADMIN-SUPPORT-1). The server stays the authority: a `403` comes back
/// as a failure and is shown as a normal state.
class AnalyticsAccess extends Equatable {
  const AnalyticsAccess({
    required this.canExport,
    required this.canViewUserCounts,
  });

  /// Moderators read the metrics and the funnel only.
  const AnalyticsAccess.readOnly()
    : canExport = false,
      canViewUserCounts = false;

  /// Admins export the metrics and read the regulator counter.
  const AnalyticsAccess.full() : canExport = true, canViewUserCounts = true;

  /// The access of [role], or null when the role has no metrics section
  /// (Support).
  static AnalyticsAccess? of(AdminStaffRole role) => switch (role) {
    AdminStaffRole.superAdmin ||
    AdminStaffRole.admin => const AnalyticsAccess.full(),
    AdminStaffRole.moderator => const AnalyticsAccess.readOnly(),
    AdminStaffRole.support => null,
  };

  /// CSV exports are bulk exports: Admin only (BRQ-13 R11, S8 step 5).
  final bool canExport;

  /// The users from Kazakhstan: Admin only (BRQ-13 S4).
  final bool canViewUserCounts;

  @override
  List<Object?> get props => [canExport, canViewUserCounts];
}
