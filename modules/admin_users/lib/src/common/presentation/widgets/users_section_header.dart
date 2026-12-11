import 'package:admin_users/src/common/config/constants/admin_users_navigation_paths.dart';
import 'package:admin_users/src/common/domain/entities/users_section_access.dart';
import 'package:admin_users/src/common/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The screens of the users section, in the order of its navigation.
enum UsersSectionScreen { users, deletions, staff }

/// The page header of a screen of the users section with the navigation
/// between them: the users, the deletion monitor (Super admin, Admin,
/// Support) and the staff accounts (Super admin). A screen the role cannot
/// open is not listed; with the users alone there is no navigation.
class UsersSectionHeader extends StatelessWidget {
  const UsersSectionHeader({
    required this.screen,
    required this.title,
    required this.description,
    required this.actions,
    this.recordCount,
    super.key,
  });

  /// The screen shown.
  final UsersSectionScreen screen;
  final String title;
  final String description;
  final int? recordCount;
  final List<Widget> actions;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<UsersSectionAccessBloc, UsersSectionAccess>(
    builder: (context, access) {
      final l10n = context.l10n;
      final screens = [
        for (final item in UsersSectionScreen.values)
          if (item == screen ||
              switch (item) {
                UsersSectionScreen.users => true,
                UsersSectionScreen.deletions => access.canSeeDeletions,
                UsersSectionScreen.staff => access.canSeeStaffAccounts,
              })
            item,
      ];
      return KezinAdminPageHeader(
        title: title,
        description: description,
        recordCount: recordCount,
        actions: actions,
        navigation: KezinSectionNavigation(
          semanticLabel: l10n.usersScreensLabel,
          selectedIndex: screens.indexOf(screen),
          links: [
            for (final item in screens)
              KezinSectionLink(
                label: switch (item) {
                  UsersSectionScreen.users => l10n.usersTitle,
                  UsersSectionScreen.deletions => l10n.usersLinkDeletions,
                  UsersSectionScreen.staff => l10n.usersLinkStaff,
                },
                onPressed: () => context.switchAdminScreen(switch (item) {
                  UsersSectionScreen.users => AdminUsersNavigationPaths.search,
                  UsersSectionScreen.deletions =>
                    AdminUsersNavigationPaths.deletions,
                  UsersSectionScreen.staff => AdminUsersNavigationPaths.staff,
                }),
              ),
          ],
        ),
      );
    },
  );
}
