import 'dart:async';

import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_time_formatter.dart';
import 'package:admin_moderation/src/common/presentation/widgets/moderation_section_header.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/queue/queue_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/queue_row_mapper.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/case_registration_dialog.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/queue_filter_panel.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The moderation queue screen body (BRQ-13 S1): the table of queue items
/// with the filter panel beside it. A `403` shows "Not available for your
/// role" and nothing else; other failures are the table's own error state
/// with a retry (no network has its own text).
class QueueView extends StatefulWidget {
  const QueueView({super.key});

  @override
  State<QueueView> createState() => _QueueViewState();
}

class _QueueViewState extends State<QueueView> {
  static const double _panelWidth = 400;

  bool _filtersOpen = false;

  /// The Filters button gets focus back when the panel closes (NFR-06).
  final _filtersButton = FocusNode(debugLabel: 'Queue filters button');

  @override
  void dispose() {
    _filtersButton.dispose();
    super.dispose();
  }

  void _toggleFilters() {
    if (_filtersOpen) {
      _closeFilters();
    } else {
      setState(() => _filtersOpen = true);
    }
  }

  void _closeFilters() {
    setState(() => _filtersOpen = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _filtersButton.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) => BlocListener<QueueBloc, QueueState>(
    listenWhen: (previous, current) =>
        previous.status != current.status &&
        current.failure != null &&
        current.items.isNotEmpty,
    listener: (context, state) => KezinSnackbar.show(
      context,
      message: state.failure?.messageTextOrDefault(context) ?? '',
      tone: KezinSnackbarTone.error,
    ),
    child: BlocBuilder<QueueBloc, QueueState>(
      builder: (context, state) {
        final failure = state.failure;
        if (failure != null && failure.isForbidden) {
          return const Center(child: AdminNotAvailableState());
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing24,
          children: [
            _QueueHeader(
              state: state,
              filtersButton: _filtersButton,
              onToggleFilters: _toggleFilters,
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KezinSpacing.spacing24,
                children: [
                  Expanded(
                    child: _QueueTable(state: state, onOpen: _open),
                  ),
                  if (_filtersOpen)
                    SizedBox(
                      width: _panelWidth,
                      child: QueueFilterPanel(
                        filter: state.filter,
                        onClose: _closeFilters,
                        onApply: (filter) {
                          context.read<QueueBloc>().add(
                            QueueFilterChangedEvent(filter),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  void _open(QueueItem item) {
    final path = _pathOf(item);
    if (path != null) {
      context.openAdminPath(path);
      return;
    }
    KezinSnackbar.show(context, message: context.l10n.queueOpenUnavailable);
  }

  static String? _pathOf(QueueItem item) {
    final caseId = item.caseId;
    final groupId = item.caseGroupId;
    return switch (item.itemKind) {
      QueueItemKind.singleCase when caseId != null =>
        AdminModerationPaths.caseOf(caseId),
      QueueItemKind.caseGroup when groupId != null =>
        AdminModerationNavigationPaths.groupOf(groupId),
      QueueItemKind.invitationFile when groupId != null =>
        AdminModerationNavigationPaths.fileOf(groupId),
      _ => null,
    };
  }
}

/// The page header of the queue: Refresh, Filters and, for the roles that
/// may, "Register a case".
class _QueueHeader extends StatelessWidget {
  const _QueueHeader({
    required this.state,
    required this.onToggleFilters,
    required this.filtersButton,
  });

  final QueueState state;
  final VoidCallback onToggleFilters;
  final FocusNode filtersButton;

  /// Opens the registration dialog; a registered case reloads the queue,
  /// where it sits at its legal deadline, and its number and deadline show
  /// in a snackbar (BRQ-13 4.3, §5).
  Future<void> _register(BuildContext context, QueueBloc bloc) async {
    final registered = await CaseRegistrationDialog.show(context);
    if (registered == null || !context.mounted) return;
    bloc.add(const QueueRefreshedEvent());
    final l10n = context.l10n;
    KezinSnackbar.show(
      context,
      message: l10n.registerCaseRegistered(
        registered.caseNumber,
        ReportTimeFormatter(
          l10n: l10n,
          now: DateTime.now(),
        ).dateTime(registered.dueAt),
      ),
      tone: KezinSnackbarTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<QueueBloc>();
    final active = state.filter.activeCount;
    final failed = state.failure != null && state.items.isEmpty;
    return ModerationSectionHeader(
      screen: ModerationScreen.queue,
      title: l10n.queueTitle,
      recordCount: failed ? null : state.totalItems,
      actions: [
        KezinButton(
          label: l10n.queueRefresh,
          type: KezinButtonType.text,
          expand: false,
          // A load over shown rows is a refresh; an empty table shows its
          // own progress.
          loading: state.status.isLoading && state.items.isNotEmpty,
          onPressed: () => bloc.add(const QueueRefreshedEvent()),
        ),
        KezinButton(
          label: active == 0
              ? l10n.queueFilters
              : l10n.queueFiltersWithCount(active),
          type: KezinButtonType.outlined,
          expand: false,
          focusNode: filtersButton,
          onPressed: onToggleFilters,
        ),
        if (state.canRegister)
          KezinButton(
            label: l10n.queueRegisterCase,
            expand: false,
            onPressed: () => unawaited(_register(context, bloc)),
          ),
      ],
    );
  }
}

class _QueueTable extends StatefulWidget {
  const _QueueTable({required this.state, required this.onOpen});

  final QueueState state;
  final ValueChanged<QueueItem> onOpen;

  @override
  State<_QueueTable> createState() => _QueueTableState();
}

class _QueueTableState extends State<_QueueTable> {
  List<KezinQueueRow> _rows = const [];
  Map<String, QueueItem> _byId = const {};
  List<QueueItem>? _builtFrom;
  Locale? _builtLocale;
  DateTime? _builtNow;

  /// The time of the last minute tick: relative deadline texts ("in 3
  /// days", "2 hours overdue") follow it between loads.
  DateTime? _tickedAt;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 60),
      (_) => setState(() => _tickedAt = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final bloc = context.read<QueueBloc>();
    final locale = Localizations.localeOf(context);
    // Rows are rebuilt only for new items or a new language: the table keys
    // its rows by identity, so a stable list keeps keyboard focus.
    final loadedAt = state.loadedAt;
    final tickedAt = _tickedAt;
    final now =
        tickedAt != null && (loadedAt == null || tickedAt.isAfter(loadedAt))
        ? tickedAt
        : loadedAt ?? DateTime.now();
    if (!identical(_builtFrom, state.items) ||
        _builtLocale != locale ||
        _builtNow != now) {
      _builtFrom = state.items;
      _builtLocale = locale;
      _builtNow = now;
      _byId = {for (final item in state.items) item.id: item};
      _rows = QueueRowMapper(
        l10n: l10n,
        now: now,
      ).rows(state.items);
    }
    // A load over shown rows is a refresh: its progress is the Refresh
    // button's loading state; only an empty table shows its own.
    final loading = state.status.isLoading;
    final refreshing = loading && state.items.isNotEmpty;
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    return KezinQueueTable(
      rows: _rows,
      loading: loading && !refreshing,
      labels: KezinQueueTableLabels(
        tableLabel: l10n.queueTableLabel,
        caseColumn: l10n.queueColumnCase,
        kindColumn: l10n.queueColumnKindCategory,
        targetColumn: l10n.queueColumnTarget,
        severityColumn: l10n.queueColumnSeverity,
        statusColumn: l10n.queueColumnStatusAssignee,
        legalDeadlineColumn: l10n.queueColumnLegalDeadline,
        targetDeadlineColumn: l10n.queueColumnTargetDeadline,
        emptyValue: l10n.queueEmptyValue,
      ),
      empty: KezinTableMessage(
        title: l10n.queueEmptyTitle,
        description: state.filter.isActive
            ? l10n.queueEmptyFilteredDescription
            : l10n.queueEmptyDescription,
      ),
      error: failure == null
          ? null
          : KezinTableMessage(
              title: offline ? l10n.queueOfflineTitle : l10n.queueErrorTitle,
              description: offline
                  ? l10n.queueOfflineDescription
                  : l10n.queueErrorDescription,
              actionLabel: l10n.queueRetry,
              onAction: () => bloc.add(const QueueRefreshedEvent()),
            ),
      onRowTap: (row) {
        final item = _byId[row.id];
        if (item != null) widget.onOpen(item);
      },
      pagination: state.totalPages <= 1
          ? null
          : KezinDesktopPagination(
              currentIndex: (state.page - 1).clamp(0, state.totalPages - 1),
              pageCount: state.totalPages,
              rangeLabel: l10n.queuePagination(state.page, state.totalPages),
              onChanged: (index) => bloc.add(QueuePageChangedEvent(index + 1)),
            ),
    );
  }
}
