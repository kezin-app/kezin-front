import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:admin_users/src/features/users/presentation/widgets/user_status_chip.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UserHeaderCard extends StatelessWidget {
  const UserHeaderCard({required this.user, required this.profile, super.key});

  final User user;
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final displayName = profile?.fullName.trim();
    final title = displayName == null || displayName.isEmpty
        ? user.email
        : displayName;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignRadiusTokens.sm),
        side: BorderSide(color: context.designColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DesignSpacingTokens.lg),
        child: Row(
          children: [
            KezinAvatar(
              size: KezinAvatarSize.extraLarge,
              name: title,
              image: resolveMediaImage(
                profile?.avatarUrl,
                baseUrl: context.di<CoreAppConfig>().baseUrl,
                version: profile?.updatedAt,
                maxWidth: mediaDecodeSize(
                  context,
                  KezinAvatarSize.extraLarge.dimension,
                ),
                maxHeight: mediaDecodeSize(
                  context,
                  KezinAvatarSize.extraLarge.dimension,
                ),
              ),
              // The name is shown next to it.
              excludeFromSemantics: true,
            ),
            const SizedBox(width: DesignSpacingTokens.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.designTextTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: DesignSpacingTokens.xs),
                  SelectableText(
                    user.email,
                    style: context.designTextTheme.bodyLarge?.copyWith(
                      color: context.designColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: DesignSpacingTokens.sm),
                  Wrap(
                    spacing: DesignSpacingTokens.sm,
                    runSpacing: DesignSpacingTokens.xs,
                    children: [
                      UserStatusChip(status: user.status),
                      KezinStatusLabel(
                        label: user.role.localizedName(l10n),
                        icon: KezinIcons.person,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
