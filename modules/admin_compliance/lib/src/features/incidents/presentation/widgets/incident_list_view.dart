import 'dart:async';

import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_list/incident_list_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_register_dialog.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The incident list (BRQ-13 S5, A14; AC11): number, title, status, discovery
/// time and the authority deadline, sortable by both times and narrowed by
/// status. A deadline that passed is marked in red from the server's flag
/// (R10, NFR-11); nothing is computed here. Incident entries have no edit or
/// delete control; the screen says so (R6).
class IncidentListView extends StatelessWidget {
  const IncidentListView({this.openIncident = push, super.key});

  /// Opens the incident with the given id; the screen's router by default.
  final void Function(BuildContext context, String incidentId) openIncident;

  static void push(BuildContext context, String incidentId) => unawaited(
    context.router.push(AdminIncidentRoute(incidentId: incidentId)),
  );

  Future<void> _register(BuildContext context) async {
    final bloc = context.read<IncidentListBloc>();
    final l10n = context.l10n;
    final incident = await IncidentRegisterDialog.show(context);
    if (incident == null) return;
    bloc.add(const IncidentListRefreshedEvent());
    if (!context.mounted) return;
    final format = ComplianceFormatter(l10n);
    DsSnackbar.show(
      context,
      message: l10n.incidentRegisteredMessage(
        incident.summary.number,
        format.dateTime(incident.summary.authorityDueAt),
      ),
    );
    openIncident(context, incident.incidentId);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<IncidentListBloc, IncidentListState>(
        builder: (context, state) {
          final failure = state.items.isEmpty ? state.failure : null;
          if (failure != null && failure.isForbidden) {
            return const Center(child: AdminNotAvailableState());
          }
          return _IncidentsTable(
            state: state,
            onRegister: () => unawaited(_register(context)),
            onOpen: (id) => openIncident(context, id),
          );
        },
      );
}

class _IncidentsTable extends StatelessWidget {
  const _IncidentsTable({
    required this.state,
    required this.onRegister,
    required this.onOpen,
  });

  final IncidentListState state;
  final VoidCallback onRegister;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<IncidentListBloc>();
    final format = ComplianceFormatter(l10n);
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isInitial || state.status.isLoading;
    final query = state.query;
    final filtered = query.status != null;
    final sorted = query.sortKey == IncidentSortKey.discoveredAt ? 3 : 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        AdminPageHeader(
          onBack: () => context.router.maybePop(),
          title: l10n.incidentsTitle,
          description: l10n.incidentsDescription,
          recordCount: failure == null ? state.totalItems : null,
          actions: [
            DsButton(
              label: l10n.complianceRefresh,
              type: DsButtonType.text,
              loading: loading && state.refreshing,
              onPressed: loading
                  ? null
                  : () => bloc.add(const IncidentListRefreshedEvent()),
            ),
            DsButton(
              label: l10n.incidentsRegister,
              expand: false,
              onPressed: onRegister,
            ),
          ],
        ),
        DsBanner(
          title: l10n.incidentsImmutableTitle,
          message: l10n.incidentsImmutableMessage,
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.incidentsTableLabel,
            child: DsTable<IncidentSummary>(
              rows: state.items,
              loading: loading && !state.refreshing,
              sortColumnIndex: sorted,
              sortAscending: query.ascending,
              onRowTap: (row) => onOpen(row.incidentId),
              empty: DsTableMessage(
                title: filtered
                    ? l10n.incidentsEmptyFilteredTitle
                    : l10n.incidentsEmptyTitle,
                description: filtered
                    ? l10n.incidentsEmptyFilteredDescription
                    : l10n.incidentsEmptyDescription,
              ),
              error: failure == null
                  ? null
                  : DsTableMessage(
                      title: offline
                          ? l10n.complianceOfflineTitle
                          : l10n.complianceErrorTitle,
                      description: offline
                          ? l10n.complianceOfflineDescription
                          : failure.incidentMessage(l10n),
                      actionLabel: l10n.complianceRetry,
                      onAction: () =>
                          bloc.add(const IncidentListRefreshedEvent()),
                    ),
              header: DsTableHeader(
                filters: [
                  // Index 0 is "All"; index n is the status n - 1.
                  DsSelectField<int>(
                    label: l10n.incidentsColumnStatus,
                    options: [
                      DsSelectOption(
                        value: 0,
                        label: l10n.incidentsFilterAll,
                      ),
                      for (final status in IncidentStatus.values)
                        DsSelectOption(
                          value: status.index + 1,
                          label: status.label(l10n),
                        ),
                    ],
                    value: (query.status?.index ?? -1) + 1,
                    onChanged: (value) => bloc.add(
                      IncidentListStatusChangedEvent(
                        value == null || value == 0
                            ? null
                            : IncidentStatus.values[value - 1],
                      ),
                    ),
                  ),
                ],
              ),
              columns: [
                DsTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnNumber,
                  width: 128,
                  cellBuilder: (context, row) => DsTableCell.text(row.number),
                ),
                DsTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnTitle,
                  width: 224,
                  flex: 1,
                  cellBuilder: (context, row) => DsTableCell.text(row.title),
                ),
                DsTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnStatus,
                  width: 200,
                  cellBuilder: (context, row) => DsTableCell.status(
                    DsStatusLabel(
                      label: row.status.label(l10n),
                      tone: row.status.tone,
                    ),
                  ),
                ),
                DsTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnDiscovered,
                  width: 184,
                  onSort: () => bloc.add(
                    const IncidentListSortChangedEvent(
                      IncidentSortKey.discoveredAt,
                    ),
                  ),
                  cellBuilder: (context, row) =>
                      DsTableCell.text(format.dateTime(row.discoveredAt)),
                ),
                DsTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnDeadline,
                  width: 272,
                  onSort: () => bloc.add(
                    const IncidentListSortChangedEvent(
                      IncidentSortKey.authorityDueAt,
                    ),
                  ),
                  cellBuilder: (context, row) => DsTableCell.text(
                    format.dateTime(row.authorityDueAt),
                    status: row.isAuthorityOverdue
                        ? DsStatusLabel(
                            label: l10n.incidentsOverdue,
                            tone: DsStatusTone.error,
                          )
                        : null,
                  ),
                ),
                DsTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnActions,
                  width: 104,
                  cellBuilder: (context, row) => DsTableCell.actions([
                    DsButton(
                      label: l10n.incidentsOpen,
                      type: DsButtonType.text,
                      size: DsButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.incidentsOpenSemantics(row.number),
                      onPressed: () => onOpen(row.incidentId),
                    ),
                  ]),
                ),
              ],
              pagination: state.totalPages <= 1
                  ? null
                  : DsDesktopPagination(
                      currentIndex: (query.page - 1).clamp(
                        0,
                        state.totalPages - 1,
                      ),
                      pageCount: state.totalPages,
                      rangeLabel: l10n.compliancePagination(
                        query.page,
                        state.totalPages,
                      ),
                      onChanged: (index) =>
                          bloc.add(IncidentListPageChangedEvent(index + 1)),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
