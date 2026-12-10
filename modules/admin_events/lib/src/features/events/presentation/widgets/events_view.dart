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
/// of events and the filter panel beside it. A `403` shows "Not available
/// for your role" and nothing else; other failures are the table's own error
/// state with a retry (no network has its own text).
class EventsView extends StatefulWidget {
  const EventsView({super.key});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  static const double _panelWidth = 400;

  bool _filtersOpen = false;

  /// The Refresh button started the load that runs: its progress shows on
  /// that button, not on the table.
  bool _refreshRequested = false;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<EventsBloc, EventsState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.failure != null &&
            current.items.isNotEmpty,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message: state.failure?.eventMessage(context.l10n) ?? '',
          tone: KezinSnackbarTone.error,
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
        return Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing24,
            children: [
              Expanded(
                child: _EventsTable(
                  state: state,
                  refreshing: _refreshRequested,
                  onRefresh: () {
                    setState(() => _refreshRequested = true);
                    context.read<EventsBloc>().add(
                      const EventsRefreshedEvent(),
                    );
                  },
                  onToggleFilters: () =>
                      setState(() => _filtersOpen = !_filtersOpen),
                ),
              ),
              if (_filtersOpen)
                SizedBox(
                  width: _panelWidth,
                  child: EventsFilterPanel(
                    filter: state.filter,
                    onClose: () => setState(() => _filtersOpen = false),
                    onApply: (filter) => context.read<EventsBloc>().add(
                      EventsFilterChangedEvent(filter),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _EventsTable extends StatelessWidget {
  const _EventsTable({
    required this.state,
    required this.refreshing,
    required this.onRefresh,
    required this.onToggleFilters,
  });

  final EventsState state;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onToggleFilters;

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
      EventSortKey.startAt => 3,
      EventSortKey.createdAt => 4,
      EventSortKey.reviewDueAt => 5,
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.eventsTableLabel,
      child: KezinTable<EventSummary>(
        rows: state.items,
        loading: loading && !refreshing,
        sortColumnIndex: sortColumn,
        sortAscending: state.filter.ascending,
        empty: KezinTableMessage(
          title: l10n.eventsEmptyTitle,
          description: state.filter.isActive
              ? l10n.eventsEmptyFilteredDescription
              : l10n.eventsEmptyDescription,
        ),
        error: failure == null
            ? null
            : KezinTableMessage(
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
        header: KezinTableHeader(
          title: l10n.eventsTitle,
          description: l10n.eventsDescription,
          recordCount: failure == null ? state.totalItems : null,
          search: KezinSearchBar(
            placeholder: l10n.eventsSearchPlaceholder,
            semanticLabel: l10n.eventsSearchLabel,
            onSubmitted: (value) => bloc.add(
              EventsFilterChangedEvent(state.filter.copyWith(query: value)),
            ),
            onCleared: () => bloc.add(
              EventsFilterChangedEvent(state.filter.copyWith(query: '')),
            ),
          ),
          actions: [
            KezinButton(
              label: l10n.eventsRefresh,
              type: KezinButtonType.text,
              loading: loading && refreshing,
              onPressed: loading && !refreshing ? null : onRefresh,
            ),
            KezinButton(
              label: active == 0
                  ? l10n.eventsFilters
                  : l10n.eventsFiltersWithCount(active),
              type: KezinButtonType.outlined,
              onPressed: onToggleFilters,
            ),
          ],
        ),
        columns: [
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnTitle,
            width: 240,
            flex: 2,
            cellBuilder: (context, row) => KezinTableCell.text(row.title),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnKind,
            width: 104,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.kind.label(l10n)),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnOrganizer,
            width: 176,
            flex: 1,
            cellBuilder: (context, row) => KezinTableCell.user(
              row.organizerDeleted ? l10n.eventsDeletedUser : row.organizerName,
            ),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnStart,
            width: 168,
            onSort: () => bloc.add(
              const EventsSortChangedEvent(EventSortKey.startAt),
            ),
            cellBuilder: (context, row) =>
                KezinTableCell.text(format.dateTime(row.startAt)),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnCreated,
            width: 168,
            onSort: () => bloc.add(
              const EventsSortChangedEvent(EventSortKey.createdAt),
            ),
            cellBuilder: (context, row) =>
                KezinTableCell.text(format.dateTime(row.createdAt)),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnReviewDue,
            width: 168,
            onSort: () => bloc.add(
              const EventsSortChangedEvent(EventSortKey.reviewDueAt),
            ),
            cellBuilder: (context, row) =>
                KezinTableCell.text(format.dateTimeOrDash(row.reviewDueAt)),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnState,
            width: 152,
            cellBuilder: (context, row) => KezinTableCell.status(
              KezinStatusLabel(
                label: row.state.label(l10n),
                tone: row.state.tone,
              ),
            ),
          ),
          KezinTableColumn<EventSummary>(
            label: l10n.eventsColumnFlags,
            width: 240,
            cellBuilder: (context, row) => KezinTableCell.custom(
              Wrap(
                spacing: KezinSpacing.spacing4,
                runSpacing: KezinSpacing.spacing4,
                children: [
                  if (row.alwaysReview)
                    KezinStatusLabel(label: l10n.eventsFlagAlwaysReview),
                  if (row.postReviewFlagged)
                    KezinStatusLabel(
                      label: l10n.eventsFlagPostReview,
                      tone: KezinStatusTone.warning,
                    ),
                  if (!row.alwaysReview && !row.postReviewFlagged)
                    Text(l10n.eventsEmptyValue),
                ],
              ),
            ),
          ),
        ],
        pagination: state.totalPages <= 1
            ? null
            : KezinDesktopPagination(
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
