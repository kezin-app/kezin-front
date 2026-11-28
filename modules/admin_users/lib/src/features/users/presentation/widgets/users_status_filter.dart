import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UsersStatusFilter extends StatelessWidget {
  const UsersStatusFilter({
    required this.value,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final UserStatus? value;
  final ValueChanged<UserStatus?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedLabel =
        value?.localizedName(l10n) ?? l10n.usersStatusFilterAll;
    final colorScheme = context.kezinColors;
    final borderColor = !enabled
        ? colorScheme.outlineVariant
        : value == null
        ? colorScheme.outlineVariant
        : colorScheme.primary;
    final foregroundColor = !enabled
        ? colorScheme.onSurface.withValues(alpha: 0.38)
        : value == null
        ? colorScheme.onSurfaceVariant
        : colorScheme.primary;
    final backgroundColor = !enabled || value == null
        ? colorScheme.surface
        : colorScheme.primaryContainer.withValues(alpha: 0.24);
    const borderRadius = KezinShape.radiusMedium;

    return PopupMenuButton<UserStatus?>(
      enabled: enabled,
      tooltip: l10n.usersStatusFilterLabel,
      offset: const Offset(0, KezinSpacing.spacing8),
      initialValue: value,
      onSelected: onChanged,
      borderRadius: borderRadius,
      shape: KezinShape.shapeMedium,
      itemBuilder: (context) => [
        PopupMenuItem<UserStatus?>(
          child: Text(l10n.usersStatusFilterAll),
        ),
        ...UserStatus.values
            .where((status) => status != UserStatus.suspended)
            .map(
              (status) => PopupMenuItem<UserStatus?>(
                value: status,
                child: Text(status.localizedName(l10n)),
              ),
            ),
      ],
      child: SizedBox(
        width: 172,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing12,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: borderRadius,
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              KezinIcon(KezinIcons.filter, size: 18, color: foregroundColor),
              const SizedBox(width: KezinSpacing.spacing8),
              Expanded(
                child: Text(
                  selectedLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.kezinText.bodyMedium?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: KezinSpacing.spacing8),
              KezinIcon(
                KezinIcons.expandMore,
                size: 18,
                color: foregroundColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
