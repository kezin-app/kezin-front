import 'dart:async';

import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/extensions/staff_role_x.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_section_gate.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

@RoutePage()
class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    // A different staff member signing in after a session ended gets a
    // fresh shell; the same one returns to their screen and input.
    key: ValueKey(
      context.select<StaffSessionBloc, String?>(
        (bloc) => bloc.state.shellUserId,
      ),
    ),
    child: const _AdminShell(),
  );
}

/// `KezinPageLayout` with the role-aware sidebar and the section content
/// (BRQ-13 4.2, R11; UX-DR1). The layout gives the landmarks and the skip
/// link to the main content.
class _AdminShell extends StatefulWidget {
  const _AdminShell();

  @override
  State<_AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<_AdminShell> {
  /// The layout the user chose with the sidebar toggle for this session
  /// (not persisted); null follows the window width. Choosing the layout
  /// the width would give returns to automatic.
  bool? _collapsed;

  void _setCollapsed(bool collapsed) {
    final automatic = KezinSidebar.isCompact(context);
    setState(() => _collapsed = collapsed == automatic ? null : collapsed);
  }

  /// The last signed-in staff member. While the server has ended the
  /// session and the shell waits under the sign-in screen there is none,
  /// and the shell keeps looking as it did, so the screen and its input
  /// come back unchanged for the same staff member.
  StaffMember? _lastMember;

  @override
  Widget build(BuildContext context) {
    _lastMember =
        context.select<StaffSessionBloc, StaffMember?>(
          (bloc) => bloc.state.staff,
        ) ??
        _lastMember;
    final member = _lastMember;
    final role = member?.role.navigationRole;
    final staff = member == null || role == null
        ? null
        : AdminCurrentStaff(
            userId: member.userId,
            email: member.email,
            displayName: member.displayName,
            role: role,
          );
    final sections = role == null
        ? const <AdminSection>[]
        : AdminSection.forRole(role);

    // Each built section is a tab with its own router: leaving a section
    // for another keeps the screens opened in it, and the sidebar returns
    // to them (selecting the section shown goes back to its first screen).
    return AutoTabsRouter(
      routes: AdminAppRouter.shellTabs,
      builder: (context, content) {
        final tabs = AutoTabsRouter.of(context, watch: true);
        final current = AdminAppRouter.sectionOfTab(tabs.current);
        // The unread alert count of the sidebar badge: asked for on every
        // navigation and at an interval while the tab is visible (BRQ-13 A2).
        // Browser notifications: the explanation after sign-in and the
        // registration of this browser (BRQ-13 A2).
        return StaffWebPushSync(
          child: StaffAlertsBadgeSync(
            refreshKey: tabs.currentUrl,
            child: Scaffold(
              body: KezinPageLayout(
                container: KezinPageContainer.wide,
                scrollable: false,
                navigation: Sidebar(
                  sections: sections,
                  selected: current,
                  badges: context.read<AdminSectionBadges>(),
                  staff: staff,
                  collapsed: _collapsed,
                  onCollapsedChanged: _setCollapsed,
                  onSectionSelected: (section) => _selectSection(tabs, section),
                  onSignOut: () => _confirmSignOut(context),
                ),
                // The router stays mounted, so the sidebar can leave a section
                // the role cannot use; the gate only withholds its content.
                body: AdminSectionGate(
                  section: current,
                  role: role,
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Shows [section]: its own tab when its module is built (back to its
  /// first screen when it is the one shown), otherwise the section's page
  /// of the catch-all tab.
  void _selectSection(TabsRouter tabs, AdminSection section) {
    final index = AdminAppRouter.tabIndexOf(tabs, section);
    if (index == null) {
      unawaited(
        tabs.navigatePath(AdminAppNavigationPaths.section(section)),
      );
    } else if (tabs.activeIndex == index) {
      tabs.stackRouterOfIndex(index)?.popUntilRoot();
    } else {
      tabs.setActiveIndex(index);
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final accepted = await KezinAlert.show<bool>(
      context,
      title: context.l10n.logoutTitle,
      description: context.l10n.logoutMessage,
      tone: KezinOverlayTone.warning,
      primaryAction: KezinOverlayAction(
        label: context.l10n.logout,
        value: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: context.l10n.cancel,
        value: false,
      ),
    );
    if ((accepted ?? false) && context.mounted) {
      // This browser stops getting pushes for the member signing out.
      await sl<StaffWebPushBloc>().unregisterBeforeSignOut();
      if (!context.mounted) return;
      context.router.markUrlStateForReplace();
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.loggedOut(),
      );
    }
  }
}
