import 'dart:async';

import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/widgets/compliance_back_button.dart';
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
    KezinSnackbar.show(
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
          return Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing24),
            child: _IncidentsTable(
              state: state,
              onRegister: () => unawaited(_register(context)),
              onOpen: (id) => openIncident(context, id),
            ),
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
    final loading = state.status.isLoading;
    final query = state.query;
    final filtered = query.status != null;
    final sorted = query.sortKey == IncidentSortKey.discoveredAt ? 3 : 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        const ComplianceBackButton(),
        KezinBanner(
          title: l10n.incidentsImmutableTitle,
          message: l10n.incidentsImmutableMessage,
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.incidentsTableLabel,
            child: KezinTable<IncidentSummary>(
              rows: state.items,
              loading: loading && !state.refreshing,
              sortColumnIndex: sorted,
              sortAscending: query.ascending,
              onRowTap: (row) => onOpen(row.incidentId),
              empty: KezinTableMessage(
                title: filtered
                    ? l10n.incidentsEmptyFilteredTitle
                    : l10n.incidentsEmptyTitle,
                description: filtered
                    ? l10n.incidentsEmptyFilteredDescription
                    : l10n.incidentsEmptyDescription,
              ),
              error: failure == null
                  ? null
                  : KezinTableMessage(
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
              header: KezinTableHeader(
                title: l10n.incidentsTitle,
                description: l10n.incidentsDescription,
                recordCount: failure == null ? state.totalItems : null,
                actions: [
                  KezinButton(
                    label: l10n.complianceRefresh,
                    type: KezinButtonType.text,
                    loading: loading && state.refreshing,
                    onPressed: loading
                        ? null
                        : () => bloc.add(const IncidentListRefreshedEvent()),
                  ),
                  KezinButton(
                    label: l10n.incidentsRegister,
                    expand: false,
                    onPressed: onRegister,
                  ),
                ],
                filters: [
                  // Index 0 is "All"; index n is the status n - 1.
                  KezinSelectField<int>(
                    label: l10n.incidentsColumnStatus,
                    options: [
                      KezinSelectOption(
                        value: 0,
                        label: l10n.incidentsFilterAll,
                      ),
                      for (final status in IncidentStatus.values)
                        KezinSelectOption(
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
                KezinTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnNumber,
                  width: 144,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.number),
                ),
                KezinTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnTitle,
                  width: 320,
                  flex: 1,
                  cellBuilder: (context, row) => KezinTableCell.text(row.title),
                ),
                KezinTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnStatus,
                  width: 208,
                  cellBuilder: (context, row) => KezinTableCell.status(
                    KezinStatusLabel(
                      label: row.status.label(l10n),
                      tone: row.status.tone,
                    ),
                  ),
                ),
                KezinTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnDiscovered,
                  width: 192,
                  onSort: () => bloc.add(
                    const IncidentListSortChangedEvent(
                      IncidentSortKey.discoveredAt,
                    ),
                  ),
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.dateTime(row.discoveredAt)),
                ),
                KezinTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnDeadline,
                  width: 288,
                  onSort: () => bloc.add(
                    const IncidentListSortChangedEvent(
                      IncidentSortKey.authorityDueAt,
                    ),
                  ),
                  cellBuilder: (context, row) => row.isAuthorityOverdue
                      ? KezinTableCell.status(
                          KezinStatusLabel(
                            label:
                                '${l10n.incidentsOverdue}: '
                                '${format.dateTime(row.authorityDueAt)}',
                            tone: KezinStatusTone.error,
                          ),
                        )
                      : KezinTableCell.text(
                          format.dateTime(row.authorityDueAt),
                        ),
                ),
                KezinTableColumn<IncidentSummary>(
                  label: l10n.incidentsColumnActions,
                  width: 144,
                  cellBuilder: (context, row) => KezinTableCell.actions([
                    KezinButton(
                      label: l10n.incidentsOpen,
                      type: KezinButtonType.text,
                      size: KezinButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.incidentsOpenSemantics(row.number),
                      onPressed: () => onOpen(row.incidentId),
                    ),
                  ]),
                ),
              ],
              pagination: state.totalPages <= 1
                  ? null
                  : KezinDesktopPagination(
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
