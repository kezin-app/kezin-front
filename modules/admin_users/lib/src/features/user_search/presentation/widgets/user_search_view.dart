import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:admin_users/src/features/user_search/presentation/blocs/user_search/user_search_bloc.dart';
import 'package:admin_users/src/features/user_search/presentation/extensions/user_search_labels_x.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/user_search_by_chips.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/user_search_filter_panel.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/users_list_view.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/users_search_bar.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/users_section_links.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The users screen body (BRQ-13 S3 step 1): the table with its search and
/// the filter panel beside it. A `403` shows "Not available for your role"
/// and nothing else; a failed reload with rows shown is an error snackbar,
/// the table's own error state only appears with no rows.
class UserSearchView extends StatefulWidget {
  const UserSearchView({super.key});

  @override
  State<UserSearchView> createState() => _UserSearchViewState();
}

class _UserSearchViewState extends State<UserSearchView> {
  static const double _panelWidth = 400;

  bool _filtersOpen = false;

  @override
  Widget build(BuildContext context) =>
      BlocListener<UserSearchBloc, UserSearchState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.failure != null &&
            current.users.isNotEmpty,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message:
              state.failure?.searchRefusalText(context.l10n) ??
              state.failure?.messageTextOrDefault(context) ??
              '',
          tone: KezinSnackbarTone.error,
        ),
        child: BlocBuilder<UserSearchBloc, UserSearchState>(
          builder: (context, state) {
            final failure = state.failure;
            if (failure != null && failure.isForbidden) {
              return const Center(child: AdminNotAvailableState());
            }
            return Padding(
              padding: const EdgeInsets.all(KezinSpacing.spacing24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KezinSpacing.spacing24,
                children: [
                  Expanded(
                    child: _UsersTable(
                      state: state,
                      onOpen: _open,
                      onToggleFilters: () =>
                          setState(() => _filtersOpen = !_filtersOpen),
                    ),
                  ),
                  if (_filtersOpen)
                    SizedBox(
                      width: _panelWidth,
                      child: UserSearchFilterPanel(
                        status: state.query.status,
                        onClose: () => setState(() => _filtersOpen = false),
                        onApply: (status) => context.read<UserSearchBloc>().add(
                          UserSearchStatusChangedEvent(status),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );

  /// Opens the profile through the route registry (BRQ-13 S3 step 2): the
  /// profile screen belongs to the same module's later story, so until it
  /// registers its route the row says the profile is not available.
  void _open(AdminUserSummary user) {
    final contract = AdminUserProfileRouteContract(userId: user.userId);
    if (context.canOpenAdminRoute(contract)) {
      context.openAdminRoute(contract);
      return;
    }
    KezinSnackbar.show(context, message: context.l10n.usersOpenUnavailable);
  }
}

class _UsersTable extends StatelessWidget {
  const _UsersTable({
    required this.state,
    required this.onOpen,
    required this.onToggleFilters,
  });

  final UserSearchState state;
  final ValueChanged<AdminUserSummary> onOpen;
  final VoidCallback onToggleFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<UserSearchBloc>();
    final loading = state.status.isLoading;
    final failure = state.users.isEmpty ? state.failure : null;
    final query = state.query;
    final filtered = query.status != UserStatusFilter.all;
    return UsersListView(
      users: state.users,
      loading: loading,
      failure: failure,
      searching: query.hasText || filtered,
      onRetry: () => bloc.add(const UserSearchRefreshedEvent()),
      onUserTap: onOpen,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          UsersSectionLinks(
            builder: (context, links) => KezinTableHeader(
              title: l10n.usersTitle,
              recordCount: failure == null ? state.totalItems : null,
              actions: [
                KezinButton(
                  label: l10n.usersRefresh,
                  type: KezinButtonType.text,
                  onPressed: loading
                      ? null
                      : () => bloc.add(const UserSearchRefreshedEvent()),
                ),
                ...links,
              ],
              search: UsersSearchBar(
                initialValue: query.text,
                activeSearch: query.text,
                onSearch: (text) => bloc.add(UserSearchSubmittedEvent(text)),
              ),
              filtersAction: KezinButton(
                label: filtered
                    ? l10n.usersFiltersWithCount(1)
                    : l10n.usersFilters,
                type: KezinButtonType.outlined,
                onPressed: onToggleFilters,
              ),
            ),
          ),
          UserSearchByChips(
            selected: query.searchBy,
            onChanged: (by) => bloc.add(UserSearchByChangedEvent(by)),
          ),
          Text(
            l10n.usersSearchHelp,
            style: context.kezinText.bodySmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      pagination: state.totalPages <= 1
          ? null
          : KezinDesktopPagination(
              currentIndex: (state.page - 1).clamp(0, state.totalPages - 1),
              pageCount: state.totalPages,
              rangeLabel: l10n.usersPagination(state.page, state.totalPages),
              onChanged: (index) =>
                  bloc.add(UserSearchPageChangedEvent(index + 1)),
            ),
    );
  }
}
