import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/common/presentation/widgets/user_status_chip.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:admin_users/src/features/user_search/presentation/extensions/user_search_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';

/// The users list as a `KezinTable` (BRQ-13 S3 step 1): display name, masked
/// phone (the last four digits only, R7), status and registration time. A
/// row calls [onUserTap]. Loading (skeletons without rows, a progress line
/// while rows stay), empty and error states, the [header] and the
/// [pagination] are the table's own; a refused search shows its own text,
/// no connection its own, and the error state has a retry.
class UsersListView extends StatelessWidget {
  const UsersListView({
    required this.users,
    required this.onRetry,
    required this.onUserTap,
    this.searching = false,
    this.header,
    this.loading = false,
    this.failure,
    this.pagination,
    super.key,
  });

  final List<AdminUserSummary> users;
  final VoidCallback onRetry;
  final ValueChanged<AdminUserSummary> onUserTap;

  /// Whether the list is narrowed by a search text or a filter (the empty
  /// state then says nothing matched).
  final bool searching;
  final Widget? header;
  final bool loading;

  /// The load failure; shown as the table's error state.
  final Failure? failure;
  final Widget? pagination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AdminUsersFormatter(l10n);
    final failure = this.failure;
    final offline = failure is NoConnectionFailure;
    final refusal = failure?.searchRefusalText(l10n);
    return KezinTable<AdminUserSummary>(
      rows: users,
      loading: loading,
      empty: KezinTableMessage(
        title: l10n.usersEmptyTitle,
        description: searching
            ? l10n.usersEmptyFilteredDescription
            : l10n.usersEmptyDescription,
      ),
      error: failure == null
          ? null
          : KezinTableMessage(
              title: offline
                  ? l10n.usersOfflineTitle
                  : refusal == null
                  ? l10n.usersErrorTitle
                  : l10n.usersSearchRefusedTitle,
              description: offline
                  ? l10n.usersOfflineDescription
                  : refusal ?? l10n.usersErrorDescription,
              actionLabel: l10n.usersRetry,
              onAction: onRetry,
            ),
      pagination: pagination,
      header: header,
      onRowTap: onUserTap,
      columns: [
        KezinTableColumn(
          label: l10n.usersColumnName,
          width: 180,
          flex: 2,
          cellBuilder: (context, user) =>
              KezinTableCell.text(user.displayName ?? l10n.usersErasedName),
        ),
        KezinTableColumn(
          label: l10n.usersColumnPhone,
          width: 130,
          flex: 1,
          cellBuilder: (context, user) {
            final last4 = user.phoneLast4;
            return KezinTableCell.text(
              last4 == null ? l10n.usersNoPhone : l10n.usersPhoneMasked(last4),
            );
          },
        ),
        KezinTableColumn(
          label: l10n.usersColumnStatus,
          width: 180,
          cellBuilder: (context, user) =>
              KezinTableCell.status(UserStatusChip(status: user.status)),
        ),
        KezinTableColumn(
          label: l10n.usersColumnRegistered,
          width: 190,
          cellBuilder: (context, user) => KezinTableCell.date(
            format.dateTime(user.createdAt),
          ),
        ),
      ],
    );
  }
}
