import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The users table pagination: `KezinDesktopPagination` for the 1-based
/// pages of [pagination] with «Страница 2 из 12» as its range;
/// [onPageChanged] gets the 1-based page.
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
    final count = pagination.totalPages < 1 ? 1 : pagination.totalPages;
    // A stale page (after the total shrank) or no pages: show and report
    // a page that exists.
    final page = pagination.page.clamp(1, count);
    return KezinDesktopPagination(
      currentIndex: page - 1,
      pageCount: count,
      rangeLabel: context.l10n.usersPagination(page, count),
      loading: loading,
      onChanged: (index) => onPageChanged(index + 1),
    );
  }
}
