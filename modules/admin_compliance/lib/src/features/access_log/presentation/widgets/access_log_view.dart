import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/log_code_labels_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/log_object_path.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/presentation/blocs/access_log/access_log_bloc.dart';
import 'package:admin_compliance/src/features/access_log/presentation/extensions/access_kind_labels_x.dart';
import 'package:admin_compliance/src/features/access_log/presentation/widgets/access_log_filter_panel.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The access log (BRQ-13 R7): every full-profile view, case view, export
/// and deletion with actor, time, object and reason, newest first. The
/// screen says that entries older than 12 months are removed and that
/// reading the log is itself logged. There is no edit or delete control.
class AccessLogView extends StatelessWidget {
  const AccessLogView({super.key});

  Future<void> _openFilters(BuildContext context) {
    final bloc = context.read<AccessLogBloc>();
    return KezinDesktopFilterPanel.show(
      context,
      semanticLabel: context.l10n.complianceFiltersTitle,
      builder: (context, close) => AccessLogFilterPanel(
        filter: bloc.state.filter,
        onClose: close,
        onApply: (filter) {
          bloc.add(AccessLogFilterChangedEvent(filter));
          close();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccessLogBloc, AccessLogState>(
        builder: (context, state) {
          final failure = state.items.isEmpty ? state.failure : null;
          if (failure != null && failure.isForbidden) {
            return const Center(child: AdminNotAvailableState());
          }
          return _AccessLogTable(
            state: state,
            onOpenFilters: () => unawaited(_openFilters(context)),
          );
        },
      );
}

class _AccessLogTable extends StatelessWidget {
  const _AccessLogTable({
    required this.state,
    required this.onOpenFilters,
  });

  final AccessLogState state;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AccessLogBloc>();
    final format = ComplianceFormatter(l10n);
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isInitial || state.status.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinAdminPageHeader(
          onBack: () => context.router.maybePop(),
          title: l10n.accessLogTitle,
          description: l10n.accessLogDescription,
          recordCount: failure == null ? state.totalItems : null,
          actions: [
            KezinButton(
              label: l10n.complianceRefresh,
              type: KezinButtonType.text,
              loading: loading && state.refreshing,
              onPressed: loading
                  ? null
                  : () => bloc.add(const AccessLogRefreshedEvent()),
            ),
            KezinButton(
              label: state.filter.isActive
                  ? l10n.complianceFiltersActive
                  : l10n.complianceFiltersTitle,
              type: KezinButtonType.outlined,
              expand: false,
              onPressed: onOpenFilters,
            ),
          ],
        ),
        KezinBanner(
          title: l10n.accessLogNoticeTitle,
          message: l10n.accessLogNoticeMessage,
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.accessLogTableLabel,
            child: KezinTable<AccessLogEntry>(
              rows: state.items,
              loading: loading && !state.refreshing,
              // A row opens what was looked at, else its case, where the
              // admin has a page for it.
              onRowTap: (entry) {
                final path =
                    logObjectPath(
                      entry.objectType,
                      entry.objectId,
                      caseId: entry.caseId,
                    ) ??
                    logCasePath(entry.objectType, entry.caseId);
                if (path != null) context.openAdminPath(path);
              },
              empty: KezinTableMessage(
                title: state.filter.isActive
                    ? l10n.accessLogEmptyFilteredTitle
                    : l10n.accessLogEmptyTitle,
                description: state.filter.isActive
                    ? l10n.actionLogEmptyFilteredDescription
                    : l10n.accessLogEmptyDescription,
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
                      onAction: () => bloc.add(const AccessLogRefreshedEvent()),
                    ),
              columns: [
                KezinTableColumn<AccessLogEntry>(
                  label: l10n.accessLogColumnTime,
                  width: 184,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.dateTime(row.occurredAt)),
                ),
                KezinTableColumn<AccessLogEntry>(
                  label: l10n.accessLogColumnActor,
                  width: 176,
                  flex: 1,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    row.actor.name(l10n),
                    secondary: row.actor.roleUnderName(l10n),
                  ),
                ),
                KezinTableColumn<AccessLogEntry>(
                  label: l10n.accessLogColumnKind,
                  width: 168,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.kind.label(l10n)),
                ),
                KezinTableColumn<AccessLogEntry>(
                  label: l10n.accessLogColumnObject,
                  width: 272,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    l10n.logObjectName(row.objectType),
                    secondary: row.objectId,
                  ),
                ),
                KezinTableColumn<AccessLogEntry>(
                  label: l10n.accessLogColumnReason,
                  width: 168,
                  flex: 1,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.reason ?? l10n.complianceNone),
                ),
                KezinTableColumn<AccessLogEntry>(
                  label: l10n.accessLogColumnRemoved,
                  width: 144,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.dateText(row.purgeAfter)),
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
                          bloc.add(AccessLogPageChangedEvent(index + 1)),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
