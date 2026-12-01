import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:admin_users/src/features/user_search/presentation/extensions/user_search_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The filter panel of the users list (BRQ-13 S3 step 1): a
/// `KezinDesktopFilterPanel` with `KezinAdminUserFilterContent`, the status
/// group only. The choice is kept as a draft and reaches the list on Apply.
class UserSearchFilterPanel extends StatefulWidget {
  const UserSearchFilterPanel({
    required this.status,
    required this.onApply,
    required this.onClose,
    super.key,
  });

  /// The status filter now applied.
  final UserStatusFilter status;
  final ValueChanged<UserStatusFilter> onApply;
  final VoidCallback onClose;

  @override
  State<UserSearchFilterPanel> createState() => _UserSearchFilterPanelState();
}

class _UserSearchFilterPanelState extends State<UserSearchFilterPanel> {
  late UserStatusFilter _draft = widget.status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinDesktopFilterPanel(
      title: l10n.usersFilters,
      subtitle: l10n.usersFiltersSubtitle,
      resetLabel: l10n.usersFiltersReset,
      onReset: _draft == UserStatusFilter.all
          ? null
          : () => setState(() => _draft = UserStatusFilter.all),
      applyLabel: l10n.usersFiltersApply,
      onApply: () => widget.onApply(_draft),
      onClose: widget.onClose,
      content: KezinAdminUserFilterContent(
        statusTitle: l10n.usersFilterStatus,
        statusOptions: [
          for (final filter in UserStatusFilter.values)
            KezinFilterOption(id: filter.name, label: filter.label(l10n)),
        ],
        selectedStatusId: _draft.name,
        onStatusChanged: (id) => setState(
          () => _draft = UserStatusFilter.values.asNameMap()[id] ?? _draft,
        ),
      ),
    );
  }
}
