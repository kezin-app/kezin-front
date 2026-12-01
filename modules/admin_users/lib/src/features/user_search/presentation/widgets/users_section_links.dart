import 'package:admin_users/src/common/config/router/admin_users_router.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/users_section_access.dart';
import 'package:admin_users/src/features/user_search/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The links of the users section to its other screens: the deletion monitor
/// (Super admin, Admin, Support) and the staff accounts (Super admin). A link
/// a role cannot use is not shown.
class UsersSectionLinks extends StatelessWidget {
  const UsersSectionLinks({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<UsersSectionAccessBloc, UsersSectionAccess>(
        builder: (context, access) {
          final l10n = context.l10n;
          if (!access.canSeeDeletions && !access.canSeeStaffAccounts) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              KezinSpacing.spacing24,
              KezinSpacing.spacing16,
              KezinSpacing.spacing24,
              0,
            ),
            child: Wrap(
              spacing: KezinSpacing.spacing12,
              runSpacing: KezinSpacing.spacing8,
              children: [
                if (access.canSeeDeletions)
                  KezinButton(
                    label: l10n.usersLinkDeletions,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () =>
                        context.router.pushPath(AdminUsersPaths.deletions),
                  ),
                if (access.canSeeStaffAccounts)
                  KezinButton(
                    label: l10n.usersLinkStaff,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () =>
                        context.router.pushPath(AdminUsersPaths.staff),
                  ),
              ],
            ),
          );
        },
      );
}
