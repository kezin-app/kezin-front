import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/common/presentation/widgets/users_section_header.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/presentation/blocs/account_deletions_bloc.dart';
import 'package:admin_users/src/features/account_deletions/presentation/extensions/account_deletion_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The deletion monitor (BRQ-13 R8, A11, 4.6 Deletion job): every deletion
/// job, user-, staff- or system-started, with its status, due date and held
/// scopes, earliest due date first. A job the server flags `due_soon` is
/// marked. Read-only for every role that sees it (Super admin, Admin,
/// Support); a moderator gets "not available". A row opens the profile of
/// the user when a screen registered it.
class AccountDeletionsView extends StatelessWidget {
  const AccountDeletionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      AccountDeletionsBloc,
      UserListState<AccountDeletionPage>
    >(
      builder: (context, state) {
        final failure = state.failure;
        if (failure != null && failure.isForbidden) {
          return const Center(child: AdminNotAvailableState());
        }
        final bloc = context.read<AccountDeletionsBloc>();
        final page = state.data;
        // Before the first request the list is not known to be empty.
        final loading = state.status.isInitial || state.status.isLoading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing24,
          children: [
            UsersSectionHeader(
              screen: UsersSectionScreen.deletions,
              title: l10n.deletionTitle,
              description: l10n.deletionSubtitle,
              recordCount: page?.totalItems,
              actions: [
                KezinButton(
                  label: l10n.usersRefresh,
                  type: KezinButtonType.text,
                  loading: loading && state.refreshing,
                  onPressed: loading && !state.refreshing
                      ? null
                      : () => bloc.add(
                          const UserListRefreshedEvent(fromButton: true),
                        ),
                ),
              ],
            ),
            Expanded(
              child: KezinTable<AccountDeletion>(
                rows: page?.items ?? const [],
                loading: loading && !state.refreshing,
                empty: KezinTableMessage(
                  title: l10n.deletionEmptyTitle,
                  description: l10n.deletionEmptyDescription,
                ),
                error: failure == null || page != null
                    ? null
                    : KezinTableMessage(
                        title: failure is NoConnectionFailure
                            ? l10n.usersOfflineTitle
                            : l10n.usersErrorTitle,
                        description: failure.usersMessage(l10n),
                        actionLabel: l10n.usersRetry,
                        onAction: () =>
                            bloc.add(const UserListRefreshedEvent()),
                      ),
                onRowTap: (job) => context.openAdminPath(
                  AdminUsersPaths.profileOf(job.userId),
                ),
                columns: [
                  KezinTableColumn(
                    label: l10n.deletionColumnUser,
                    width: 140,
                    cellBuilder: (context, job) => KezinTableCell.text(
                      l10n.deletionUserRef(
                        job.userId.substring(
                          job.userId.length < 8 ? 0 : job.userId.length - 8,
                        ),
                      ),
                    ),
                  ),
                  KezinTableColumn(
                    label: l10n.deletionColumnStarted,
                    width: 220,
                    flex: 1,
                    cellBuilder: (context, job) => KezinTableCell.text(
                      '${job.source.label(l10n)} · ${job.reason.label(l10n)}',
                    ),
                  ),
                  KezinTableColumn(
                    label: l10n.deletionColumnStatus,
                    width: 210,
                    cellBuilder: (context, job) => KezinTableCell.status(
                      KezinStatusLabel(
                        label: job.status.label(l10n),
                        tone: job.status.tone,
                      ),
                    ),
                  ),
                  KezinTableColumn(
                    label: l10n.deletionColumnDue,
                    width: 240,
                    cellBuilder: (context, job) => KezinTableCell.custom(
                      Wrap(
                        spacing: KezinSpacing.spacing8,
                        runSpacing: KezinSpacing.spacing4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(AdminUsersFormatter(l10n).dateText(job.dueOn)),
                          if (job.dueSoon &&
                              job.status != AccountDeletionStatus.completed)
                            KezinStatusLabel(
                              label: l10n.deletionDueSoon,
                              tone: KezinStatusTone.error,
                            ),
                        ],
                      ),
                    ),
                  ),
                  KezinTableColumn(
                    label: l10n.deletionColumnHeld,
                    flex: 2,
                    width: 260,
                    cellBuilder: (context, job) => KezinTableCell.text(
                      job.heldScopes.isEmpty
                          ? l10n.deletionNothingHeld
                          : job.heldScopes
                                .map((s) => '${s.scope}: ${s.reason}')
                                .join('; '),
                    ),
                  ),
                ],
                pagination: page == null || page.totalPages <= 1
                    ? null
                    : KezinDesktopPagination(
                        currentIndex: (page.page - 1).clamp(
                          0,
                          page.totalPages - 1,
                        ),
                        pageCount: page.totalPages,
                        rangeLabel: l10n.usersPagination(
                          page.page,
                          page.totalPages,
                        ),
                        onChanged: (index) =>
                            bloc.add(UserListPageChangedEvent(index + 1)),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
