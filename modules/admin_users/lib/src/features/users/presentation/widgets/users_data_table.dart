import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/domain/entities/users_query.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:admin_users/src/features/users/presentation/widgets/user_status_chip.dart';
import 'package:admin_users/src/features/users/presentation/widgets/user_verified_icon.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The admin users list as a `KezinTable`: email (user cell), role,
/// status, verified, profile completed and created at; a row calls
/// [onUserTap]. Loading (skeletons without rows, a progress line while
/// rows stay), empty and error states, the [header] and the [pagination]
/// are the table's own.
class UsersDataTable extends StatelessWidget {
  const UsersDataTable({
    required this.users,
    required this.query,
    required this.onSortChanged,
    required this.onRetry,
    required this.onUserTap,
    this.header,
    this.loading = false,
    this.failure,
    this.pagination,
    super.key,
  });

  final List<User> users;
  final UsersQuery query;
  final ValueChanged<UsersSortField> onSortChanged;
  final VoidCallback onRetry;
  final ValueChanged<User> onUserTap;
  final Widget? header;
  final bool loading;

  /// The load failure; shown as the table's error state.
  final Failure? failure;
  final Widget? pagination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateFormat = DateFormat.yMd(l10n.localeName).add_Hm();
    final failure = this.failure;
    return KezinTable<User>(
      rows: users,
      loading: loading,
      empty: KezinTableMessage(title: l10n.usersEmpty),
      error: failure == null
          ? null
          : KezinTableMessage(
              title: l10n.usersLoadFailed,
              description: failure.messageTextOrDefault(context),
              actionLabel: l10n.usersRetry,
              onAction: onRetry,
            ),
      pagination: pagination,
      header: header,
      onRowTap: onUserTap,
      sortColumnIndex: switch (query.sortField) {
        UsersSortField.email => 0,
        UsersSortField.role => 1,
        UsersSortField.status => 2,
        UsersSortField.isVerified => 3,
        UsersSortField.createdAt => 5,
        UsersSortField.fullName || UsersSortField.phoneNumber => null,
      },
      sortAscending: query.sortDirection == UsersSortDirection.ascending,
      columns: [
        KezinTableColumn(
          label: l10n.usersColumnEmail,
          width: 320,
          flex: 2,
          onSort: () => onSortChanged(UsersSortField.email),
          cellBuilder: (context, user) => KezinTableCell.text(user.email),
        ),
        KezinTableColumn(
          label: l10n.usersColumnRole,
          width: 160,
          flex: 1,
          onSort: () => onSortChanged(UsersSortField.role),
          cellBuilder: (context, user) =>
              KezinTableCell.text(user.role.localizedName(l10n)),
        ),
        KezinTableColumn(
          label: l10n.usersColumnStatus,
          width: 160,
          onSort: () => onSortChanged(UsersSortField.status),
          cellBuilder: (context, user) =>
              KezinTableCell.status(UserStatusChip(status: user.status)),
        ),
        KezinTableColumn(
          label: l10n.usersColumnVerified,
          width: 160,
          onSort: () => onSortChanged(UsersSortField.isVerified),
          cellBuilder: (context, user) => KezinTableCell.custom(
            UserVerifiedIcon(verified: user.isVerified),
          ),
        ),
        KezinTableColumn(
          label: l10n.usersColumnProfileCompleted,
          width: 160,
          cellBuilder: (context, user) => KezinTableCell.text(
            user.isUserDataUploaded ? l10n.usersYes : l10n.usersNo,
          ),
        ),
        KezinTableColumn(
          label: l10n.usersColumnCreatedAt,
          onSort: () => onSortChanged(UsersSortField.createdAt),
          cellBuilder: (context, user) => KezinTableCell.date(
            dateFormat.format(user.createdAt.toLocal()),
          ),
        ),
      ],
    );
  }
}
