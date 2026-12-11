import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/widgets/moderation_section_header.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_archive/stop_word_archive_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_update/stop_word_update_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_words/stop_words_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/extensions/stop_word_formatter.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/extensions/stop_word_labels_x.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_word_actions_cell.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_word_add_dialog.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_word_archive_dialog.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_word_edit_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The stop-word list (BRQ-04 S5, R11): the KZ, RU and EN terms that screen
/// events before publication, with their language, severity and dates,
/// sortable by term and date and narrowed by language and severity. The
/// header explains that a clear match refuses publication citing P19 and an
/// ambiguous match sends the event to review. A moderator adds, edits and
/// removes terms; Support sees the table without those buttons. A `403`
/// shows "Not available for your role".
class StopWordsView extends StatelessWidget {
  const StopWordsView({super.key});

  static const _all = 'all';

  /// The width of the columns before the actions, of the two row buttons and
  /// of the row menu that replaces them when the buttons do not fit.
  static const double _dataWidth = 840;
  static const double _buttonsWidth = 256;
  static const double _menuWidth = 110;

  Future<void> _add(BuildContext context) async {
    final bloc = context.read<StopWordsBloc>();
    final added = await StopWordAddDialog.show(context);
    if (!added) return;
    bloc.add(const StopWordsRefreshedEvent());
    if (context.mounted) {
      KezinSnackbar.show(
        context,
        message: context.l10n.stopWordAdded,
        tone: KezinSnackbarTone.success,
      );
    }
  }

  Future<void> _edit(BuildContext context, StopWord word) async {
    final bloc = context.read<StopWordsBloc>();
    final updateBloc = context.read<StopWordUpdateBloc>();
    final edited = await StopWordEditDialog.show(context, word: word);
    bloc.add(const StopWordsRefreshedEvent());
    if (!context.mounted) return;
    if (edited) {
      KezinSnackbar.show(
        context,
        message: context.l10n.stopWordSaved,
        tone: KezinSnackbarTone.success,
      );
      return;
    }
    // Removed meanwhile: the list reloaded, and says why.
    final failure = updateBloc.state.failure;
    if (failure != null && failure.isStopWordStale) {
      KezinSnackbar.show(
        context,
        message: failure.stopWordMessage(context.l10n),
        tone: KezinSnackbarTone.error,
      );
    }
  }

  Future<void> _remove(BuildContext context, StopWord word) async {
    final bloc = context.read<StopWordsBloc>();
    final archiveBloc = context.read<StopWordArchiveBloc>();
    final removed = await StopWordArchiveDialog.show(context, word: word);
    bloc.add(const StopWordsRefreshedEvent());
    if (!context.mounted) return;
    if (removed) {
      KezinSnackbar.show(
        context,
        message: context.l10n.stopWordRemoved,
        tone: KezinSnackbarTone.success,
      );
      return;
    }
    final failure = archiveBloc.state.failure;
    if (failure != null && failure.isStopWordStale) {
      KezinSnackbar.show(
        context,
        message: failure.stopWordMessage(context.l10n),
        tone: KezinSnackbarTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<StopWordsBloc>();
    final state = context.watch<StopWordsBloc>().state;
    final failure = state.items.isEmpty ? state.failure : null;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    final offline = failure is NoConnectionFailure;
    // A load over shown rows is a refresh: its progress is the Refresh
    // button's loading state; only an empty table shows its own.
    final loading = state.status.isLoading;
    final refreshing = loading && state.items.isNotEmpty;
    final format = StopWordFormatter(l10n);
    final sorted = switch (state.sortKey) {
      StopWordSortKey.term => 0,
      StopWordSortKey.addedAt => 3,
      StopWordSortKey.updatedAt => 4,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        ModerationSectionHeader(
          screen: ModerationScreen.stopWords,
          title: l10n.stopWordsTitle,
          description: l10n.stopWordsDescription,
          recordCount: failure == null ? state.totalItems : null,
          actions: [
            KezinButton(
              label: l10n.queueRefresh,
              type: KezinButtonType.text,
              expand: false,
              loading: refreshing,
              onPressed: () => bloc.add(const StopWordsRefreshedEvent()),
            ),
            if (state.canEdit)
              KezinButton(
                label: l10n.stopWordsAdd,
                expand: false,
                onPressed: () => _add(context),
              ),
          ],
        ),
        KezinFilterRow(
          filters: [
            KezinSelectField<String>(
              label: l10n.stopWordsColumnLanguage,
              options: [
                KezinSelectOption(value: _all, label: l10n.stopWordsFilterAll),
                for (final language in StopWordLanguage.values)
                  KezinSelectOption(
                    value: language.name,
                    label: language.label(l10n),
                  ),
              ],
              value: state.language?.name ?? _all,
              onChanged: (id) => bloc.add(
                StopWordsFilterChangedEvent(
                  language: StopWordLanguage.values.asNameMap()[id],
                  severity: state.severity,
                ),
              ),
            ),
            KezinSelectField<String>(
              label: l10n.stopWordsColumnSeverity,
              options: [
                KezinSelectOption(value: _all, label: l10n.stopWordsFilterAll),
                for (final severity in StopWordSeverity.values)
                  KezinSelectOption(
                    value: severity.name,
                    label: severity.label(l10n),
                  ),
              ],
              value: state.severity?.name ?? _all,
              onChanged: (id) => bloc.add(
                StopWordsFilterChangedEvent(
                  language: state.language,
                  severity: StopWordSeverity.values.asNameMap()[id],
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.stopWordsTableLabel,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxWidth < _dataWidth + _buttonsWidth;
                return KezinTable<StopWord>(
                  rows: state.items,
                  loading: loading && !refreshing,
                  sortColumnIndex: sorted,
                  sortAscending: state.ascending,
                  empty: KezinTableMessage(
                    title: l10n.stopWordsEmptyTitle,
                    description:
                        state.language == null && state.severity == null
                        ? l10n.stopWordsEmptyUnfilteredDescription
                        : l10n.stopWordsEmptyDescription,
                  ),
                  error: failure == null
                      ? null
                      : KezinTableMessage(
                          title: offline
                              ? l10n.caseOfflineTitle
                              : l10n.stopWordsErrorTitle,
                          description: offline
                              ? l10n.caseOfflineDescription
                              : l10n.stopWordsErrorDescription,
                          actionLabel: l10n.caseRetry,
                          onAction: () =>
                              bloc.add(const StopWordsRefreshedEvent()),
                        ),
                  columns: [
                    KezinTableColumn<StopWord>(
                      label: l10n.stopWordsColumnTerm,
                      width: 152,
                      flex: 1,
                      onSort: () => bloc.add(
                        const StopWordsSortChangedEvent(StopWordSortKey.term),
                      ),
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(row.term),
                    ),
                    KezinTableColumn<StopWord>(
                      label: l10n.stopWordsColumnLanguage,
                      width: 128,
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(row.language.label(l10n)),
                    ),
                    KezinTableColumn<StopWord>(
                      label: l10n.stopWordsColumnSeverity,
                      width: 160,
                      cellBuilder: (context, row) => KezinTableCell.status(
                        KezinStatusLabel(
                          label: row.severity.label(l10n),
                          tone: row.severity.tone,
                        ),
                      ),
                    ),
                    KezinTableColumn<StopWord>(
                      label: l10n.stopWordsColumnAdded,
                      width: 200,
                      onSort: () => bloc.add(
                        const StopWordsSortChangedEvent(
                          StopWordSortKey.addedAt,
                        ),
                      ),
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(format.added(row)),
                    ),
                    KezinTableColumn<StopWord>(
                      label: l10n.stopWordsColumnUpdated,
                      width: 200,
                      onSort: () => bloc.add(
                        const StopWordsSortChangedEvent(
                          StopWordSortKey.updatedAt,
                        ),
                      ),
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(format.updated(row)),
                    ),
                    if (state.canEdit)
                      KezinTableColumn<StopWord>(
                        label: l10n.stopWordsColumnActions,
                        width: compact ? _menuWidth : _buttonsWidth,
                        cellBuilder: (context, row) => StopWordActionsCell(
                          term: row.term,
                          compact: compact,
                          onEdit: () => _edit(context, row),
                          onRemove: () => _remove(context, row),
                        ),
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
                          rangeLabel: l10n.caseGroupPagination(
                            state.page,
                            state.totalPages,
                          ),
                          onChanged: (index) =>
                              bloc.add(StopWordsPageChangedEvent(index + 1)),
                        ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
