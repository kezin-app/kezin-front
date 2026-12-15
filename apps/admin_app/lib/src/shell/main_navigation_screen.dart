import 'dart:async';

import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:admin_app/src/router/admin_app_router.dart';
import 'package:admin_app/src/router/admin_screen_origins.dart';
import 'package:admin_app/src/shell/admin_section_gate.dart';
import 'package:admin_app/src/shell/admin_section_x.dart';
import 'package:admin_app/src/shell/admin_sidebar.dart';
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

  @override
  void initState() {
    super.initState();
    // A fresh shell has no screens to return from.
    _origins.forget();
    // A shell made for another staff member starts at the home, which the
    // router does not report by itself: the address would stay on the screen
    // of the one before. The old shell is gone after this frame.
    final history = context.router.root.navigationHistory;
    WidgetsBinding.instance.addPostFrameCallback((_) => history.rebuildUrl());
  }

  AdminScreenOrigins get _origins =>
      (context.router.root as AdminAppRouter).screenOrigins;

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
    final staff = _lastMember?.toCurrentStaff();
    final role = staff?.role;
    final sections = role == null
        ? const <AdminSection>[]
        : AdminSection.forRole(role);

    // Each section is a tab with its own router: leaving a section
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
                navigation: AdminSidebar(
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
                // The section names the tab while its screen has no title
                // of its own (loading, nothing found).
                body: AdminPageTitle(
                  title: current?.label(context.l10n),
                  child: AdminSectionGate(
                    section: current,
                    role: role,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Shows the tab of [section], or goes back to its first screen when it is
  /// the one shown.
  Future<void> _selectSection(TabsRouter tabs, AdminSection section) async {
    final index = AdminAppRouter.tabIndexOf(tabs, section);
    final shown = tabs.activeIndex == index;
    final unsaved = context.read<AdminUnsavedChanges?>();
    // Input on screen is asked about before the section is left; going back
    // to the first screen of the section loses what is over it (BRQ-13 R16).
    final loses =
        shown &&
        (tabs.stackRouterOfIndex(index)?.stack.length ?? 0) > 1 &&
        (unsaved?.hasUnsavedIn(section) ?? false);
    final leaves = !shown && (unsaved?.hasVisibleUnsaved ?? false);
    if (unsaved != null && (loses || leaves)) {
      final go = await unsaved.confirm(
        loses ? AdminLeaveKind.discard : AdminLeaveKind.switchSection,
      );
      if (!go || !mounted) return;
    }
    if (shown) {
      // Closing them all is not Back: stay in this section.
      _origins.forget(tabs.current.name);
      tabs.stackRouterOfIndex(index)?.popUntilRoot();
    } else {
      tabs.setActiveIndex(index);
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final accepted = await KezinAlert.show<bool>(
      context,
      title: context.l10n.logoutTitle,
      description: (context.read<AdminUnsavedChanges?>()?.hasUnsaved ?? false)
          ? context.l10n.logoutUnsavedMessage
          : context.l10n.logoutMessage,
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
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.loggedOut(),
      );
    }
  }
}
