import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar.dart';
import 'package:admin_preferences/admin_preferences.dart';
import 'package:admin_profile/admin_profile.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

@RoutePage()
class MainNavigationScreen extends StatefulWidget implements AutoRouteWrapper {
  const MainNavigationScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<UserProfileBloc>()..add(const UserProfileEvent.started()),
    child: this,
  );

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
  Widget build(BuildContext context) => AutoTabsRouter(
    routes: [const AdminDashboardRoute(), adminUsersShellRoute()],
    builder: (context, child) {
      final tabsRouter = context.tabsRouter;
      final userEmail = context.select<UserBloc, String?>(
        (bloc) => bloc.state.user?.email,
      );
      final profile = context.select<UserProfileBloc, UserProfile?>(
        (bloc) => bloc.state.profile,
      );

      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Sidebar(
              userEmail: userEmail,
              userFullName: profile?.fullName,
              userAvatarUrl: profile?.avatarUrl,
              collapsed: _collapsed,
              onCollapsedChanged: _setCollapsed,
              onEditProfileTapped: () => _showEditProfileDialog(context),
              onNotificationsTapped: () => KezinDialog.show<void>(
                context,
                builder: (_) => KezinDialog<void>(
                  title: context.l10n.notifications,
                  length: KezinDialogLength.long,
                  scrollable: false,
                  child: const NotificationsDialogView(),
                ),
              ),
              onPreferencesTapped: () => KezinDialog.show<void>(
                context,
                builder: (_) => KezinDialog<void>(
                  title: context.l10n.preferences,
                  length: KezinDialogLength.long,
                  scrollable: false,
                  child: const PreferencesDialogView(),
                ),
              ),
              onDevicesTapped: () => KezinDialog.show<void>(
                context,
                builder: (_) => KezinDialog<void>(
                  title: context.l10n.devices,
                  length: KezinDialogLength.long,
                  scrollable: false,
                  child: const DevicesDialogView(),
                ),
              ),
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

  Future<void> _showEditProfileDialog(BuildContext context) async {
    await KezinDialog.show<void>(
      context,
      builder: (_) => KezinDialog<void>(
        title: context.l10n.editProfile,
        length: KezinDialogLength.long,
        // The view scrolls itself (a Stack around a CustomScrollView).
        scrollable: false,
        child: const UserProfileEditView(),
      ),
    );
    if (context.mounted) {
      context.read<UserProfileBloc>().add(const UserProfileEvent.started());
    }
  }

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
