import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_row_mapper.dart';
import 'package:core/core.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// A `KezinCaseListTable` fed by the `CaseListBloc` above it: the members
/// of a case group or the earlier cases of a party, with the table's own
/// loading, empty, error and no-network states (retry) and its pagination.
/// A `403` shows "Not available for your role". A row calls [onOpen] with
/// the case id.
class CaseListView extends StatefulWidget {
  const CaseListView({
    required this.tableLabel,
    required this.emptyTitle,
    required this.emptyDescription,
    required this.onOpen,
    this.header,
    super.key,
  });

  final String tableLabel;
  final String emptyTitle;
  final String emptyDescription;
  final ValueChanged<String> onOpen;
  final Widget? header;

  @override
  State<CaseListView> createState() => _CaseListViewState();
}

class _CaseListViewState extends State<CaseListView> {
  List<KezinCaseListRow> _rows = const [];
  Object? _builtFrom;
  Locale? _builtLocale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<CaseListBloc>();
    final state = context.watch<CaseListBloc>().state;
    final locale = Localizations.localeOf(context);
    // Rows are rebuilt only for new items or a new language: the table keys
    // its rows by identity, so a stable list keeps keyboard focus.
    if (!identical(_builtFrom, state.items) || _builtLocale != locale) {
      _builtFrom = state.items;
      _builtLocale = locale;
      _rows = CaseRowMapper(
        l10n: l10n,
        now: state.loadedAt ?? DateTime.now(),
      ).rows(state.items);
    }
    final failure = state.items.isEmpty ? state.failure : null;
    if (failure != null && failure.isForbidden) {
      return const AdminNotAvailableState();
    }
    final offline = failure is NoConnectionFailure;
    // Only the first load fills the table with its loading rows; a reload
    // shows on the button that asked for it.
    final loading = state.status.isLoading && state.items.isEmpty;
    return KezinCaseListTable(
      rows: _rows,
      loading: loading,
      labels: KezinCaseListTableLabels(
        tableLabel: widget.tableLabel,
        caseColumn: l10n.queueColumnCase,
        kindColumn: l10n.queueColumnKind,
        targetColumn: l10n.queueColumnTarget,
        reporterColumn: l10n.caseListColumnReporter,
        statusColumn: l10n.queueColumnStatus,
        severityColumn: l10n.queueColumnSeverity,
        deadlineColumn: l10n.queueColumnLegalDeadline,
      ),
      empty: KezinTableMessage(
        title: widget.emptyTitle,
        description: widget.emptyDescription,
      ),
      error: failure == null
          ? null
          : KezinTableMessage(
              title: offline ? l10n.caseOfflineTitle : l10n.caseListErrorTitle,
              description: offline
                  ? l10n.caseOfflineDescription
                  : l10n.caseListErrorDescription,
              actionLabel: l10n.caseRetry,
              onAction: () => bloc.add(const CaseListRefreshedEvent()),
            ),
      header: widget.header,
      onRowTap: (row) => widget.onOpen(row.id),
      pagination: state.totalPages <= 1
          ? null
          : KezinDesktopPagination(
              currentIndex: (state.page - 1).clamp(0, state.totalPages - 1),
              pageCount: state.totalPages,
              rangeLabel: l10n.caseGroupPagination(
                state.page,
                state.totalPages,
              ),
              onChanged: (index) =>
                  bloc.add(CaseListPageChangedEvent(index + 1)),
            ),
    );
  }
}
