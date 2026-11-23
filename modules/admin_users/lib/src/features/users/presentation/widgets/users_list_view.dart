import 'package:admin_users/src/common/config/router/admin_users_router.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/presentation/blocs/users_list/users_list_bloc.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_active_filters_bar.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_data_table.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_filters_menu_button.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_pagination.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_search_bar.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The admin users list: a `KezinTable` with its `KezinTableHeader`
/// (title, user count, refresh, search, filters), the active filters and
/// the pagination. Rows stay while the list reloads; a failed reload with
/// rows shown is an error snackbar, the full error state only appears with
/// no rows.
class UsersListView extends StatelessWidget {
  const UsersListView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<UsersListBloc, UsersListState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status is ErrorStateStatus &&
            current.users.isNotEmpty,
        listener: (context, state) {
          if (state.status case ErrorStateStatus(:final failure)) {
            KezinSnackbar.show(
              context,
              message: failure.messageTextOrDefault(context),
              tone: KezinSnackbarTone.error,
            );
          }
        },
        child: BlocBuilder<UsersListBloc, UsersListState>(
          builder: (context, state) {
            final bloc = context.read<UsersListBloc>();
            final loading = state.status.isLoading;
            final failure = switch (state.status) {
              ErrorStateStatus(:final failure) => failure,
              _ => null,
            };
            final pagination = state.pagination;
            return Padding(
              padding: const EdgeInsets.all(KezinSpacing.spacing24),
              child: UsersDataTable(
                users: state.users,
                query: state.query,
                loading: loading,
                failure: state.users.isEmpty ? failure : null,
                onRetry: () => bloc.add(const UsersListEvent.refreshed()),
                onSortChanged: (field) =>
                    bloc.add(UsersListEvent.sortChanged(field)),
                onUserTap: (user) => context.read<CoreNavigationBloc>().add(
                  CoreNavigationEvent.push(UserRoute(userId: user.id)),
                ),
                header: _UsersHeader(state: state, loading: loading),
                pagination: pagination == null
                    ? null
                    : UsersPagination(
                        pagination: pagination,
                        loading: loading,
                        onPageChanged: (pageNumber) =>
                            bloc.add(UsersListEvent.pageChanged(pageNumber)),
                      ),
              ),
            );
          },
        ),
      );
}

/// `KezinTableHeader` of the users table, the active filters and the
/// search result line under it.
class _UsersHeader extends StatelessWidget {
  const _UsersHeader({required this.state, required this.loading});

  final UsersListState state;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<UsersListBloc>();
    final search = state.query.search;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        KezinTableHeader(
          title: l10n.usersTitle,
          recordCount: state.pagination?.totalItems,
          actions: [
            KezinButton(
              label: l10n.usersRefresh,
              type: KezinButtonType.text,
              onPressed: loading
                  ? null
                  : () => bloc.add(const UsersListEvent.refreshed()),
            ),
          ],
          search: UsersSearchBar(
            initialValue: search,
            activeSearch: search,
            onSearch: (value) =>
                bloc.add(UsersListEvent.searchSubmitted(value)),
          ),
          filtersAction: UsersFiltersMenuButton(
            query: state.query,
            enabled: !loading,
            onChanged: (query) =>
                bloc.add(UsersListEvent.filtersChanged(query)),
          ),
        ),
        if (state.query.hasFilters)
          UsersActiveFiltersBar(
            query: state.query,
            onStatusCleared: () =>
                bloc.add(const UsersListEvent.statusChanged(null)),
            onRoleCleared: () =>
                bloc.add(const UsersListEvent.roleChanged(null)),
            onIsVerifiedCleared: () =>
                bloc.add(const UsersListEvent.isVerifiedChanged()),
            onIsProfileCompletedCleared: () =>
                bloc.add(const UsersListEvent.isProfileCompletedChanged()),
            onCreatedAtRangeCleared: () =>
                bloc.add(const UsersListEvent.createdAtRangeChanged()),
          ),
        if (search != null)
          Text(
            l10n.usersSearchResults(search),
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
