import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class UsersPagination extends StatelessWidget {
  const UsersPagination({
    required this.pagination,
    required this.onPageChanged,
    super.key,
    this.loading = false,
  });

  final PaginationMeta pagination;
  final ValueChanged<int> onPageChanged;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        KezinButton(
          type: KezinButtonType.outlined,
          onPressed: loading || !pagination.hasPrevious
              ? null
              : () => onPageChanged(pagination.page - 1),
          label: l10n.usersPreviousPage,
          leadingIcon: KezinIcons.arrowBack,
        ),
        const SizedBox(width: DesignSpacingTokens.md),
        Text(l10n.usersPagination(pagination.page, pagination.totalPages)),
        const SizedBox(width: DesignSpacingTokens.md),
        KezinButton(
          type: KezinButtonType.outlined,
          onPressed: loading || !pagination.hasNext
              ? null
              : () => onPageChanged(pagination.page + 1),
          label: l10n.usersNextPage,
          trailingIcon: KezinIcons.arrowForward,
        ),
      ],
    );
  }
}
