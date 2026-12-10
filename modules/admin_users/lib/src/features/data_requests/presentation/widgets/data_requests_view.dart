import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_requests_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/extensions/data_request_labels_x.dart';
import 'package:admin_users/src/features/data_requests/presentation/widgets/data_request_create_dialog.dart';
import 'package:admin_users/src/features/data_requests/presentation/widgets/data_request_execute_dialog.dart';
import 'package:admin_users/src/features/data_requests/presentation/widgets/data_request_verify_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The data-subject requests of one user (BRQ-13 S3 step 3, A12, R8): a table
/// of type, verification state, due date and job status. Admin and Super
/// admin register a request, enter the code and run the export or the
/// deletion; Support reads; for a moderator the server answers `403` and the
/// screen says it is not available for the role. [onBack] leaves the screen.
class DataRequestsView extends StatelessWidget {
  const DataRequestsView({
    required this.userId,
    required this.onBack,
    super.key,
  });

  final String userId;
  final VoidCallback onBack;

  Future<void> _create(BuildContext context) async {
    final created = await DataRequestCreateDialog.show(context, userId: userId);
    if (created == null || !context.mounted) return;
    KezinSnackbar.show(context, message: context.l10n.dsrCodeSent);
    context.read<DataRequestsBloc>().add(const UserListRefreshedEvent());
  }

  Future<void> _verify(BuildContext context, DataRequest request) async {
    final bloc = context.read<DataRequestsBloc>();
    final done = await DataRequestVerifyDialog.show(context, request: request);
    // A rejected or expired request closes the dialog without a result; the
    // list always reloads so it shows what the server now holds.
    bloc.add(const UserListRefreshedEvent());
    if (done != null && context.mounted) {
      KezinSnackbar.show(context, message: context.l10n.dsrVerified);
    }
  }

  Future<void> _execute(BuildContext context, DataRequest request) async {
    final bloc = context.read<DataRequestsBloc>();
    final done = await DataRequestExecuteDialog.show(context, request: request);
    if (done == null) return;
    bloc.add(const UserListRefreshedEvent());
    if (context.mounted) {
      KezinSnackbar.show(
        context,
        message: done.kind == DataRequestKind.export
            ? context.l10n.dsrExportStarted
            : context.l10n.dsrDeletionStarted,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<DataRequestsBloc, UserListState<OpenedDataRequests>>(
      builder: (context, state) {
        final failure = state.failure;
        if (failure != null && failure.isForbidden) {
          return const Center(child: AdminNotAvailableState());
        }
        final bloc = context.read<DataRequestsBloc>();
        final opened = state.data;
        final loading = state.status.isLoading;
        final canManage = opened?.canManage ?? false;
        final page = opened?.page;
        final format = DateFormat.yMd(l10n.localeName).add_Hm();
        return Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing12,
            children: [
              Expanded(
                child: KezinTable<DataRequest>(
                  rows: page?.requests ?? const [],
                  loading: loading && !state.refreshing,
                  empty: KezinTableMessage(
                    title: l10n.dsrEmptyTitle,
                    description: l10n.dsrEmptyDescription,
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
                  header: KezinTableHeader(
                    title: l10n.dsrTitle,
                    description: l10n.dsrSubtitle,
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
                      KezinButton(
                        label: l10n.profileBack,
                        type: KezinButtonType.outlined,
                        onPressed: onBack,
                      ),
                      if (canManage)
                        KezinButton(
                          label: l10n.dsrCreate,
                          semanticLabel: l10n.dsrCreateSemantics,
                          onPressed: () => _create(context),
                        ),
                    ],
                  ),
                  columns: [
                    KezinTableColumn(
                      label: l10n.dsrColumnType,
                      width: 180,
                      cellBuilder: (context, request) =>
                          KezinTableCell.text(request.kind.label(l10n)),
                    ),
                    KezinTableColumn(
                      label: l10n.dsrColumnState,
                      width: 220,
                      cellBuilder: (context, request) => KezinTableCell.status(
                        KezinStatusLabel(
                          label: request.status.label(l10n),
                          tone: request.status.tone,
                        ),
                      ),
                    ),
                    KezinTableColumn(
                      label: l10n.dsrColumnReceived,
                      width: 190,
                      cellBuilder: (context, request) => KezinTableCell.date(
                        '${format.format(request.receivedAt.toLocal())} · '
                        '${request.channel.label(l10n)}',
                      ),
                    ),
                    KezinTableColumn(
                      label: l10n.dsrColumnDue,
                      width: 140,
                      cellBuilder: (context, request) => KezinTableCell.date(
                        switch (DateTime.tryParse(request.dueOn ?? '')) {
                          final due? => DateFormat.yMd(
                            l10n.localeName,
                          ).format(due),
                          _ => l10n.dsrNoDueDate,
                        },
                      ),
                    ),
                    KezinTableColumn(
                      label: l10n.dsrColumnJob,
                      flex: 2,
                      width: 320,
                      cellBuilder: (context, request) =>
                          KezinTableCell.text(request.jobText(l10n)),
                    ),
                    if (canManage)
                      KezinTableColumn(
                        label: l10n.dsrColumnActions,
                        width: 340,
                        cellBuilder: (context, request) =>
                            KezinTableCell.actions([
                              if (request.awaitsCode)
                                KezinButton(
                                  label: l10n.dsrEnterCode,
                                  type: KezinButtonType.outlined,
                                  size: KezinButtonSize.small,
                                  expand: false,
                                  onPressed: () => _verify(context, request),
                                ),
                              if (request.canExecute)
                                KezinButton(
                                  label: request.kind == DataRequestKind.export
                                      ? l10n.dsrExecuteExport
                                      : l10n.dsrExecuteDeletion,
                                  type: KezinButtonType.outlined,
                                  size: KezinButtonSize.small,
                                  expand: false,
                                  onPressed: () => _execute(context, request),
                                ),
                            ]),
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
              Text(
                l10n.dsrKeptNote,
                style: context.kezinText.bodySmall?.copyWith(
                  color: context.kezinColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
