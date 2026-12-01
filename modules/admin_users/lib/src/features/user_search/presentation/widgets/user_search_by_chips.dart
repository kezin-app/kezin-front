import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/presentation/extensions/user_search_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// What the search text is matched against (`search_by`): one choice chip
/// each, Automatic by default. The group is named for screen readers.
class UserSearchByChips extends StatelessWidget {
  const UserSearchByChips({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final UserSearchBy selected;
  final ValueChanged<UserSearchBy> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      label: l10n.usersSearchByLabel,
      child: Wrap(
        spacing: KezinSpacing.spacing8,
        runSpacing: KezinSpacing.spacing8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.usersSearchByLabel,
            style: context.kezinText.labelLarge?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
          for (final by in UserSearchBy.values)
            KezinChoiceChip(
              label: by.label(l10n),
              selected: by == selected,
              onSelected: () => onChanged(by),
            ),
        ],
      ),
    );
  }
}
