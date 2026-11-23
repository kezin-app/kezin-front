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
        borderRadius: KezinShape.radiusSmall,
        side: BorderSide(color: context.kezinColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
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
            const SizedBox(width: KezinSpacing.spacing24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.kezinText.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: KezinSpacing.spacing8),
                  SelectableText(
                    user.email,
                    style: context.kezinText.bodyLarge?.copyWith(
                      color: context.kezinColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: KezinSpacing.spacing12),
                  Wrap(
                    spacing: KezinSpacing.spacing12,
                    runSpacing: KezinSpacing.spacing8,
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
