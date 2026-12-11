import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// Shows [child] (the shell's content router) unless [section] is one
/// [role] cannot use: then the "Not available for your role" state takes
/// its place and [child] is never built, so no screen of the hidden
/// section requests data (Q-ADMIN-USERS-5, Q-ADMIN-SUPPORT-1). The server
/// stays the authority; this only keeps the screen from asking. The shell
/// takes [section] from its active tab.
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
