import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/presentation/blocs/events/events_bloc.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_failure_text_x.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:admin_events/src/features/events/presentation/widgets/events_filter_panel.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The event lookup screen body (BRQ-13 S3 steps 1-2): the search, the table
/// of events and the filter panel opened over it. A `403` shows "Not available
/// for your role" and nothing else; other failures are the table's own error
/// state with a retry (no network has its own text).
class EventsView extends StatefulWidget {
  const EventsView({super.key});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  final FocusNode _filtersButton = FocusNode(debugLabel: 'Events filters');

  /// The Refresh button started the load that runs: its progress shows on
  /// that button, not on the table.
  bool _refreshRequested = false;

  @override
  void dispose() {
    _filtersButton.dispose();
    super.dispose();
  }

  /// Opens the filters over the page; Apply narrows the list and closes
  /// them.
  Future<void> _openFilters() async {
    // The panel is built in its own route, which has no EventsBloc above it.
    final bloc = context.read<EventsBloc>();
    await DesktopFilterPanel.show(
      context,
      semanticLabel: context.l10n.eventsFilters,
      builder: (context, close) => EventsFilterPanel(
        filter: bloc.state.filter,
        onClose: close,
        onApply: (filter) {
          bloc.add(EventsFilterChangedEvent(filter));
          close();
        },
      ),
    );
    if (mounted) _filtersButton.requestFocus();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<EventsBloc, EventsState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.failure != null &&
            current.items.isNotEmpty,
        listener: (context, state) => DsSnackbar.show(
          context,
          message: state.failure?.eventMessage(context.l10n) ?? '',
          tone: DsSnackbarTone.error,
        ),
      ),
      BlocListener<EventsBloc, EventsState>(
        listenWhen: (previous, current) =>
            _refreshRequested && !current.status.isLoading,
        listener: (context, state) => setState(() => _refreshRequested = false),
      ),
    ],
    child: BlocBuilder<EventsBloc, EventsState>(
      builder: (context, state) {
        final failure = state.failure;
        if (failure != null && failure.isForbidden) {
          return const Center(child: AdminNotAvailableState());
        }
        final l10n = context.l10n;
        final loading = state.status.isLoading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpacing.spacing24,
          children: [
            AdminPageHeader(
              title: l10n.eventsTitle,
              description: l10n.eventsDescription,
              recordCount: failure == null || state.items.isNotEmpty
                  ? state.totalItems
                  : null,
              actions: [
                DsButton(
                  label: l10n.eventsRefresh,
                  type: DsButtonType.text,
                  loading: loading && _refreshRequested,
                  onPressed: loading && !_refreshRequested
                      ? null
                      : () {
                          setState(() => _refreshRequested = true);
                          context.read<EventsBloc>().add(
                            const EventsRefreshedEvent(),
                          );
                        },
                ),
              ],
            ),
            Expanded(
              child: _EventsTable(
                state: state,
                refreshing: _refreshRequested,
                filtersButton: _filtersButton,
                onOpenFilters: _openFilters,
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _EventsTable extends StatelessWidget {
  const _EventsTable({
    required this.state,
    required this.refreshing,
    required this.filtersButton,
    required this.onOpenFilters,
  });

  final EventsState state;
  final bool refreshing;
  final FocusNode filtersButton;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<EventsBloc>();
    final format = EventFormatter(l10n);
    final loading = state.status.isLoading;
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    final active = state.filter.activeCount;
    final sortColumn = switch (state.filter.sortKey) {
      EventSortKey.startAt => 2,
      EventSortKey.reviewDueAt => 4,
      EventSortKey.createdAt => 5,
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.eventsTableLabel,
      child: DsTable<EventSummary>(
        rows: state.items,
        loading: loading && !refreshing,
        sortColumnIndex: sortColumn,
        sortAscending: state.filter.ascending,
        empty: DsTableMessage(
          title: l10n.eventsEmptyTitle,
          description: state.filter.isActive
              ? l10n.eventsEmptyFilteredDescription
              : l10n.eventsEmptyDescription,
        ),
        error: failure == null
            ? null
            : DsTableMessage(
                title: offline
                    ? l10n.eventsOfflineTitle
                    : l10n.eventsErrorTitle,
                description: offline
                    ? l10n.eventsOfflineDescription
                    : l10n.eventsErrorDescription,
                actionLabel: l10n.eventsRetry,
                onAction: () => bloc.add(const EventsRefreshedEvent()),
              ),
        onRowTap: (row) => context.openAdminPath(
          AdminEventsPaths.eventOf(row.eventId),
        ),
        header: DsTableHeader(
          search: DsSearchBar(
            placeholder: l10n.eventsSearchPlaceholder,
            semanticLabel: l10n.eventsSearchLabel,
            onSubmitted: (value) => bloc.add(
              EventsFilterChangedEvent(state.filter.copyWith(query: value)),
            ),
            onCleared: () => bloc.add(
              EventsFilterChangedEvent(state.filter.copyWith(query: '')),
            ),
          ),
          filtersAction: DsButton(
            label: active == 0
                ? l10n.eventsFilters
                : l10n.eventsFiltersWithCount(active),
            type: DsButtonType.outlined,
            expand: false,
            focusNode: filtersButton,
            onPressed: onOpenFilters,
          ),
        ),
        columns: [
          DsTableColumn<EventSummary>(
            label: l10n.eventsColumnTitle,
            width: 208,
            flex: 3,
            cellBuilder: (context, row) =>
                DsTableCell.text(row.title, secondary: row.kind.label(l10n)),
          ),
          DsTableColumn<EventSummary>(
            label: l10n.eventsColumnState,
            width: 152,
            cellBuilder: (context, row) => DsTableCell.status(
              DsStatusLabel(
                label: row.state.label(l10n),
                tone: row.state.tone,
              ),
            ),
          ),
          DsTableColumn<EventSummary>(
            label: l10n.eventsColumnStart,
            width: 184,
            onSort: () => bloc.add(
              const EventsSortChangedEvent(EventSortKey.startAt),
            ),
            cellBuilder: (context, row) =>
                DsTableCell.text(format.dateTime(row.startAt)),
          ),
          DsTableColumn<EventSummary>(
            label: l10n.eventsColumnOrganizer,
            width: 168,
            flex: 1,
            cellBuilder: (context, row) => DsTableCell.user(
              row.organizerDeleted ? l10n.eventsDeletedUser : row.organizerName,
            ),
          ),
          DsTableColumn<EventSummary>(
            label: l10n.eventsColumnReviewDue,
            width: 200,
            onSort: () => bloc.add(
              const EventsSortChangedEvent(EventSortKey.reviewDueAt),
            ),
            cellBuilder: (context, row) => DsTableCell.text(
              format.dateTimeOrDash(row.reviewDueAt),
              secondary: row.alwaysReview || row.postReviewFlagged
                  ? [
                      if (row.alwaysReview) l10n.eventsFlagAlwaysReview,
                      if (row.postReviewFlagged) l10n.eventsFlagPostReview,
                    ].join(', ')
                  : null,
            ),
          ),
          DsTableColumn<EventSummary>(
            label: l10n.eventsColumnCreated,
            width: 184,
            onSort: () => bloc.add(
              const EventsSortChangedEvent(EventSortKey.createdAt),
            ),
            cellBuilder: (context, row) =>
                DsTableCell.text(format.dateTime(row.createdAt)),
          ),
        ],
        pagination: state.totalPages <= 1
            ? null
            : DsDesktopPagination(
                currentIndex: (state.page - 1).clamp(0, state.totalPages - 1),
                pageCount: state.totalPages,
                rangeLabel: l10n.eventsPagination(state.page, state.totalPages),
                onChanged: (index) =>
                    bloc.add(EventsPageChangedEvent(index + 1)),
              ),
      ),
    );
  }
}
