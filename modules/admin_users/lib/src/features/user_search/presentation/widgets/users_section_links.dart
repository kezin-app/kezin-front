import 'package:admin_users/src/common/config/constants/admin_users_navigation_paths.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/users_section_access.dart';
import 'package:admin_users/src/features/user_search/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// The links of the users section to its other screens, handed to
/// [builder] as actions for the users table header: the deletion monitor
/// (Super admin, Admin, Support) and the staff accounts (Super admin). A link
/// a role cannot use is not shown.
///
/// The links come as separate buttons, not one group, so the header wraps
/// them one by one and only when they do not fit.
class UsersSectionLinks extends StatelessWidget {
  const UsersSectionLinks({required this.builder, super.key});

  /// Builds the header from the visible links, in order.
  final Widget Function(BuildContext context, List<Widget> links) builder;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<UsersSectionAccessBloc, UsersSectionAccess>(
        builder: (context, access) {
          final l10n = context.l10n;
          return builder(context, [
            if (access.canSeeDeletions)
              KezinButton(
                label: l10n.usersLinkDeletions,
                type: KezinButtonType.outlined,
                expand: false,
                onPressed: () => context.openAdminPath(
                  AdminUsersNavigationPaths.deletions,
                ),
              ),
            if (access.canSeeStaffAccounts)
              KezinButton(
                label: l10n.usersLinkStaff,
                type: KezinButtonType.outlined,
                expand: false,
                onPressed: () =>
                    context.openAdminPath(AdminUsersNavigationPaths.staff),
              ),
          ]);
        },
      );
}
