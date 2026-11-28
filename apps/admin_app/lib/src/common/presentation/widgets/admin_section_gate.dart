import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The section named by the current address (`/home/<segment>/…`), or null
/// on the home and for an address that matches no section.
AdminSection? adminSectionOfPath(String path) {
  final segments = Uri.tryParse(path)?.pathSegments ?? const <String>[];
  final home = segments.indexOf(AdminAppNavigationPaths.homeSegment);
  if (home < 0 || home + 1 >= segments.length) return null;
  return AdminSection.fromSegment(segments[home + 1]);
}

/// Shows [child] (the shell's content router) unless [section] is one
/// [role] cannot use: then the "Not available for your role" state takes
/// its place and [child] is never built, so no screen of the hidden
/// section requests data (Q-ADMIN-USERS-5, Q-ADMIN-SUPPORT-1). The server
/// stays the authority; this only keeps the screen from asking. The shell
/// reads [section] from the address (`adminSectionOfPath`).
class AdminSectionGate extends StatelessWidget {
  const AdminSectionGate({
    required this.section,
    required this.child,
    super.key,
    this.role,
  });

  final AdminSection? section;

  /// The signed-in role; null shows [child] (nobody to hide a section
  /// from while the session waits under sign-in).
  final AdminStaffRole? role;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final section = this.section;
    final role = this.role;
    if (role != null && section != null && !section.isAvailableTo(role)) {
      return const AdminNotAvailableState();
    }
    return child;
  }
}
