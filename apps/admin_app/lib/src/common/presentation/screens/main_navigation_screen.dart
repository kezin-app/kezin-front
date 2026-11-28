import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

@RoutePage()
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  /// The layout the user chose with the sidebar toggle for this session
  /// (not persisted); null follows the window width. Choosing the layout
  /// the width would give returns to automatic.
  bool? _collapsed;

  void _setCollapsed(bool collapsed) {
    final automatic = KezinSidebar.isCompact(context);
    setState(() => _collapsed = collapsed == automatic ? null : collapsed);
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    // A different staff member signing in after a session ended gets a
    // fresh shell; the same one returns to their screen and input.
    key: ValueKey(
      context.select<StaffSessionBloc, String?>(
        (bloc) => bloc.state.shellUserId,
      ),
    ),
    child: _MainNavigationTabs(
      collapsed: _collapsed,
      onCollapsedChanged: _setCollapsed,
    ),
  );
}

class _MainNavigationTabs extends StatelessWidget {
  const _MainNavigationTabs({
    required this.collapsed,
    required this.onCollapsedChanged,
  });

  final bool? collapsed;
  final ValueChanged<bool> onCollapsedChanged;

  @override
  Widget build(BuildContext context) => AutoTabsRouter(
    routes: [const AdminDashboardRoute(), adminUsersShellRoute()],
    builder: (context, child) {
      final tabsRouter = context.tabsRouter;
      final userEmail = context.select<StaffSessionBloc, String?>(
        (bloc) => bloc.state.staff?.email,
      );

      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Sidebar(
              userEmail: userEmail,
              collapsed: collapsed,
              onCollapsedChanged: onCollapsedChanged,
              destinations: [
                KezinNavigationDestination(
                  label: context.l10n.dashboard,
                  icon: KezinIcons.feedOutline,
                  selectedIcon: KezinIcons.feedFilled,
                ),
                KezinNavigationDestination(
                  label: context.l10n.users,
                  icon: KezinIcons.person,
                  selectedIcon: KezinIcons.person,
                ),
              ],
              selectedIndex: tabsRouter.activeIndex,
              onSelected: tabsRouter.setActiveIndex,
              onLogout: () => _showLogoutDialog(context),
            ),
            Expanded(child: child),
          ],
        ),
      );
    },
  );

  Future<void> _showLogoutDialog(BuildContext context) async {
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
      context.router.markUrlStateForReplace();
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.loggedOut(),
      );
    }
  }
}
