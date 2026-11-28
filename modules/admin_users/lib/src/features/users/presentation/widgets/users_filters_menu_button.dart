import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/domain/entities/users_query.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_created_at_filter.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UsersFiltersMenuButton extends StatelessWidget {
  const UsersFiltersMenuButton({
    required this.query,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final UsersQuery query;
  final ValueChanged<UsersQuery> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = query.hasFilters;
    final colorScheme = context.kezinColors;
    final borderColor = !enabled
        ? colorScheme.outlineVariant
        : active
        ? colorScheme.primary
        : colorScheme.outlineVariant;
    final foregroundColor = !enabled
        ? colorScheme.onSurface.withValues(alpha: 0.38)
        : active
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;
    final backgroundColor = !enabled || !active
        ? colorScheme.surface
        : colorScheme.primaryContainer.withValues(alpha: 0.24);
    const borderRadius = KezinShape.radiusMedium;

    return InkWell(
      borderRadius: borderRadius,
      onTap: enabled ? () => _showFiltersDialog(context) : null,
      child: Container(
        width: 172,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing12),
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
                l10n.usersFiltersLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.kezinText.bodyMedium?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: KezinSpacing.spacing8),
            Icon(Icons.tune, size: 18, color: foregroundColor),
          ],
        ),
      ),
    );
  }

  Future<void> _showFiltersDialog(BuildContext context) async {
    final draft = _UsersFilterDraft.fromQuery(query);
    final materialL10n = MaterialLocalizations.of(context);
    var applied = false;
    await KezinDialog.show<void>(
      context,
      builder: (_) => KezinDialog<void>(
        title: context.l10n.usersFiltersLabel,
        primaryAction: KezinOverlayAction(
          label: materialL10n.okButtonLabel,
          onPressed: () => applied = true,
        ),
        secondaryAction: KezinOverlayAction(
          label: materialL10n.cancelButtonLabel,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            final l10n = context.l10n;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(draft.clear),
                    icon: const KezinIcon(KezinIcons.close),
                    label: Text(l10n.usersFiltersClearAll),
                  ),
                ),
                const SizedBox(height: KezinSpacing.spacing12),
                _FilterDropdown<UserStatus>(
                  label: l10n.usersStatusFilterLabel,
                  value: draft.status,
                  allLabel: l10n.usersStatusFilterAll,
                  options: UserStatus.values
                      .where((status) => status != UserStatus.suspended)
                      .map(
                        (status) => _FilterOption(
                          value: status,
                          label: status.localizedName(l10n),
                        ),
                      )
                      .toList(),
                  onChanged: (status) => setState(() => draft.status = status),
                ),
                const SizedBox(height: KezinSpacing.spacing16),
                _FilterDropdown<UserRole>(
                  label: l10n.usersRoleFilterLabel,
                  value: draft.role,
                  allLabel: l10n.usersRoleFilterAll,
                  options: UserRole.values
                      .map(
                        (role) => _FilterOption(
                          value: role,
                          label: role.localizedName(l10n),
                        ),
                      )
                      .toList(),
                  onChanged: (role) => setState(() => draft.role = role),
                ),
                const SizedBox(height: KezinSpacing.spacing16),
                Row(
                  children: [
                    Expanded(
                      child: _FilterDropdown<bool>(
                        label: l10n.usersVerifiedFilterLabel,
                        value: draft.isVerified,
                        allLabel: l10n.usersVerifiedFilterAll,
                        options: [
                          _FilterOption(value: true, label: l10n.usersYes),
                          _FilterOption(value: false, label: l10n.usersNo),
                        ],
                        onChanged: (value) =>
                            setState(() => draft.isVerified = value),
                      ),
                    ),
                    const SizedBox(width: KezinSpacing.spacing16),
                    Expanded(
                      child: _FilterDropdown<bool>(
                        label: l10n.usersProfileCompletedFilterLabel,
                        value: draft.isProfileCompleted,
                        allLabel: l10n.usersProfileCompletedFilterAll,
                        options: [
                          _FilterOption(value: true, label: l10n.usersYes),
                          _FilterOption(value: false, label: l10n.usersNo),
                        ],
                        onChanged: (value) =>
                            setState(() => draft.isProfileCompleted = value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KezinSpacing.spacing16),
                UsersCreatedAtFilter(
                  from: draft.createdAtFrom,
                  to: draft.createdAtTo,
                  onChanged: (from, to) => setState(() {
                    draft
                      ..createdAtFrom = from
                      ..createdAtTo = to;
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
    if (applied && context.mounted) {
      onChanged(draft.toQuery(query));
    }
  }
}

class _UsersFilterDraft {
  _UsersFilterDraft({
    this.status,
    this.role,
    this.isVerified,
    this.isProfileCompleted,
    this.createdAtFrom,
    this.createdAtTo,
  });

  factory _UsersFilterDraft.fromQuery(UsersQuery query) => _UsersFilterDraft(
    status: query.status,
    role: query.role,
    isVerified: query.isVerified,
    isProfileCompleted: query.isProfileCompleted,
    createdAtFrom: query.createdAtFrom,
    createdAtTo: query.createdAtTo,
  );

  UserStatus? status;
  UserRole? role;
  bool? isVerified;
  bool? isProfileCompleted;
  DateTime? createdAtFrom;
  DateTime? createdAtTo;

  void clear() {
    status = null;
    role = null;
    isVerified = null;
    isProfileCompleted = null;
    createdAtFrom = null;
    createdAtTo = null;
  }

  UsersQuery toQuery(UsersQuery source) => source.copyWithFilters(
    status: status,
    clearStatus: status == null,
    role: role,
    clearRole: role == null,
    isVerified: isVerified,
    clearIsVerified: isVerified == null,
    isProfileCompleted: isProfileCompleted,
    clearIsProfileCompleted: isProfileCompleted == null,
    createdAtFrom: createdAtFrom,
    clearCreatedAtFrom: createdAtFrom == null,
    createdAtTo: createdAtTo,
    clearCreatedAtTo: createdAtTo == null,
  );
}

class _FilterOption<T extends Object> {
  const _FilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

class _FilterDropdown<T extends Object> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.allLabel,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final String allLabel;
  final List<_FilterOption<T>> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem<T?>(child: Text(allLabel)),
        ...options.map(
          (option) => DropdownMenuItem<T?>(
            value: option.value,
            child: Text(option.label),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
