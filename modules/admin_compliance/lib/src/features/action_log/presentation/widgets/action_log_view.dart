import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log/action_log_bloc.dart';
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log_entry/action_log_entry_bloc.dart';
import 'package:admin_compliance/src/features/action_log/presentation/widgets/action_log_entry_dialog.dart';
import 'package:admin_compliance/src/features/action_log/presentation/widgets/action_log_filter_panel.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The staff action log (BRQ-13 R6, A17, AC6, AC13; Q-AUDITS-1): newest
/// first with time, actor, action, module and object. Opening a row shows
/// the entry's details and chain hash. There is no edit or delete control;
/// the screen says so. The emergency admin's actions are marked and can be
/// listed alone.
class ActionLogView extends StatefulWidget {
  const ActionLogView({super.key});

  @override
  State<ActionLogView> createState() => _ActionLogViewState();
}

class _ActionLogViewState extends State<ActionLogView> {
  static const _panelWidth = 360.0;

  bool _filtersOpen = false;

  Future<void> _open(ActionLogEntry entry) async {
    final bloc = sl<ActionLogEntryBloc>();
    try {
      await ActionLogEntryDialog.show(context, bloc: bloc, entry: entry);
    } finally {
      unawaited(bloc.close());
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ActionLogBloc, ActionLogState>(
        builder: (context, state) {
          final failure = state.items.isEmpty ? state.failure : null;
          if (failure != null && failure.isForbidden) {
            return const Center(child: AdminNotAvailableState());
          }
          return _ActionLogTable(
            state: state,
            onOpen: (entry) => unawaited(_open(entry)),
            onToggleFilters: () => setState(() => _filtersOpen = !_filtersOpen),
            filterPanel: _filtersOpen
                ? SizedBox(
                    width: _panelWidth,
                    child: ActionLogFilterPanel(
                      filter: state.filter,
                      onClose: () => setState(() => _filtersOpen = false),
                      onApply: (filter) => context.read<ActionLogBloc>().add(
                        ActionLogFilterChangedEvent(filter),
                      ),
                    ),
                  )
                : null,
          );
        },
      );
}

class _ActionLogTable extends StatelessWidget {
  const _ActionLogTable({
    required this.state,
    required this.onOpen,
    required this.onToggleFilters,
    required this.filterPanel,
  });

  final ActionLogState state;
  final ValueChanged<ActionLogEntry> onOpen;
  final VoidCallback onToggleFilters;

  /// The open filter panel beside the table, or null.
  final Widget? filterPanel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ActionLogBloc>();
    final format = ComplianceFormatter(l10n);
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinAdminPageHeader(
          onBack: () => context.router.maybePop(),
          title: l10n.actionLogTitle,
          description: l10n.actionLogDescription,
          recordCount: failure == null ? state.totalItems : null,
          actions: [
            KezinButton(
              label: l10n.complianceRefresh,
              type: KezinButtonType.text,
              loading: loading && state.refreshing,
              onPressed: loading
                  ? null
                  : () => bloc.add(const ActionLogRefreshedEvent()),
            ),
            KezinButton(
              label: state.filter.isActive
                  ? l10n.complianceFiltersActive
                  : l10n.complianceFiltersTitle,
              type: KezinButtonType.outlined,
              expand: false,
              onPressed: onToggleFilters,
            ),
          ],
        ),
        KezinBanner(
          title: l10n.actionLogImmutableTitle,
          message: l10n.actionLogImmutableMessage,
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing24,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  label: l10n.actionLogTableLabel,
                  child: KezinTable<ActionLogEntry>(
                    rows: state.items,
                    loading: loading && !state.refreshing,
                    onRowTap: onOpen,
                    empty: KezinTableMessage(
                      title: state.filter.isActive
                          ? l10n.actionLogEmptyFilteredTitle
                          : l10n.actionLogEmptyTitle,
                      description: state.filter.isActive
                          ? l10n.actionLogEmptyFilteredDescription
                          : l10n.actionLogEmptyDescription,
                    ),
                    error: failure == null
                        ? null
                        : KezinTableMessage(
                            title: offline
                                ? l10n.complianceOfflineTitle
                                : l10n.complianceErrorTitle,
                            description: offline
                                ? l10n.complianceOfflineDescription
                                : failure.complianceMessage(l10n),
                            actionLabel: l10n.complianceRetry,
                            onAction: () =>
                                bloc.add(const ActionLogRefreshedEvent()),
                          ),
                    columns: [
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnTime,
                        width: 176,
                        cellBuilder: (context, row) => KezinTableCell.text(
                          format.dateTime(row.occurredAt),
                        ),
                      ),
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnActor,
                        width: 256,
                        flex: 1,
                        cellBuilder: (context, row) =>
                            KezinTableCell.text(row.actor.label(l10n)),
                      ),
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnSession,
                        width: 160,
                        cellBuilder: (context, row) => row.actor.isEmergency
                            ? KezinTableCell.status(
                                KezinStatusLabel(
                                  label: l10n.actionLogSessionEmergency,
                                  tone: KezinStatusTone.warning,
                                ),
                              )
                            : const KezinTableCell.text(''),
                      ),
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnAction,
                        width: 296,
                        flex: 1,
                        cellBuilder: (context, row) =>
                            KezinTableCell.text(row.action),
                      ),
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnModule,
                        width: 144,
                        cellBuilder: (context, row) =>
                            KezinTableCell.text(row.module),
                      ),
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnObject,
                        width: 144,
                        cellBuilder: (context, row) =>
                            KezinTableCell.text(row.objectType),
                      ),
                      KezinTableColumn<ActionLogEntry>(
                        label: l10n.actionLogColumnActions,
                        width: 176,
                        cellBuilder: (context, row) => KezinTableCell.actions([
                          KezinButton(
                            label: l10n.actionLogOpen,
                            type: KezinButtonType.text,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.actionLogOpenSemantics(
                              row.action,
                            ),
                            onPressed: () => onOpen(row),
                          ),
                        ]),
                      ),
                    ],
                    pagination: state.totalPages <= 1
                        ? null
                        : KezinDesktopPagination(
                            currentIndex: (state.page - 1).clamp(
                              0,
                              state.totalPages - 1,
                            ),
                            pageCount: state.totalPages,
                            rangeLabel: l10n.compliancePagination(
                              state.page,
                              state.totalPages,
                            ),
                            onChanged: (index) =>
                                bloc.add(ActionLogPageChangedEvent(index + 1)),
                          ),
                  ),
                ),
              ),
              ?filterPanel,
            ],
          ),
        ),
      ],
    );
  }
}
