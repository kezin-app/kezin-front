import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/common/presentation/extensions/place_labels_x.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/presentation/blocs/place_state_change/place_state_change_bloc.dart';
import 'package:admin_places/src/features/places/presentation/blocs/places/places_bloc.dart';
import 'package:admin_places/src/features/places/presentation/extensions/place_failure_text_x.dart';
import 'package:admin_places/src/features/places/presentation/extensions/place_formatter.dart';
import 'package:admin_places/src/features/places/presentation/widgets/place_confirmation_cell.dart';
import 'package:admin_places/src/features/places/presentation/widgets/place_state_change_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The place catalog (BRQ-13 S6 steps 1-3): every place with its kind,
/// subtype, district, state, the date its information was last confirmed and
/// the 90-day flag, sorted by name, confirmation date or last change and
/// narrowed by state. A moderator archives a place or returns an archived one
/// to the picker; Support sees the table without those buttons. A `403` shows
/// "Not available for your role".
class PlacesView extends StatelessWidget {
  const PlacesView({required this.onOpenForm, super.key});

  /// Opens the place form: a new place for null, otherwise that place. The
  /// future completes when the form is left, and the list reloads then.
  final Future<void> Function(String? placeId) onOpenForm;

  static const _stateFilters = <PlaceState?>[
    null,
    PlaceState.active,
    PlaceState.archived,
  ];

  Future<void> _open(BuildContext context, String? placeId) async {
    final bloc = context.read<PlacesBloc>();
    await onOpenForm(placeId);
    bloc.add(const PlacesRefreshedEvent());
  }

  Future<void> _change(
    BuildContext context,
    Place place,
    PlaceState target,
  ) async {
    final bloc = context.read<PlacesBloc>();
    final changeBloc = context.read<PlaceStateChangeBloc>();
    final changed = await PlaceStateChangeDialog.show(
      context,
      placeId: place.placeId,
      target: target,
    );
    bloc.add(const PlacesRefreshedEvent());
    if (!context.mounted) return;
    final l10n = context.l10n;
    if (changed) {
      KezinSnackbar.show(
        context,
        message: target == PlaceState.archived
            ? l10n.placesArchived
            : l10n.placesRestored,
        tone: KezinSnackbarTone.success,
      );
      return;
    }
    // Changed or removed meanwhile: the list reloaded, and says why.
    final failure = changeBloc.state.failure;
    if (failure != null && failure.isPlaceStale) {
      KezinSnackbar.show(
        context,
        message: failure.placeMessage(l10n),
        tone: KezinSnackbarTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PlacesBloc>();
    final state = context.watch<PlacesBloc>().state;
    final failure = state.items.isEmpty ? state.failure : null;
    // The server is the authority: a 403 on any load, even a reload that
    // would keep the rows, is the not-available state.
    if (state.failure?.isForbidden ?? false) {
      return const Center(child: AdminNotAvailableState());
    }
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isLoading;
    // The Refresh button shows the progress of its own reload; the table
    // shows it for any other (a filter, a sort, the first load).
    final refreshing = loading && state.refreshing;
    final tableLoading = loading && !(refreshing && state.items.isNotEmpty);
    final format = PlaceFormatter(l10n);
    final query = state.query;
    const nameColumn = 0;
    const confirmedColumn = 5;
    const updatedColumn = 6;
    final sortColumn = switch (query.sortKey) {
      PlaceSortKey.name => nameColumn,
      PlaceSortKey.checkedAt => confirmedColumn,
      PlaceSortKey.updatedAt => updatedColumn,
    };
    return BlocListener<PlacesBloc, PlacesState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          !(current.failure?.isForbidden ?? true) &&
          current.items.isNotEmpty,
      // A reload that fails keeps the rows: say so, so they are not taken
      // for fresh.
      listener: (context, state) => KezinSnackbar.show(
        context,
        message: state.failure is NoConnectionFailure
            ? l10n.placesOfflineTitle
            : l10n.placesErrorTitle,
        tone: KezinSnackbarTone.error,
      ),
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                label: l10n.placesTableLabel,
                child: KezinTable<Place>(
                  rows: state.items,
                  loading: tableLoading,
                  sortColumnIndex: sortColumn,
                  sortAscending: query.ascending,
                  empty: KezinTableMessage(
                    title: l10n.placesEmptyTitle,
                    description: l10n.placesEmptyDescription,
                  ),
                  error: failure == null
                      ? null
                      : KezinTableMessage(
                          title: offline
                              ? l10n.placesOfflineTitle
                              : l10n.placesErrorTitle,
                          description: offline
                              ? l10n.placesOfflineDescription
                              : l10n.placesErrorDescription,
                          actionLabel: l10n.placesRetry,
                          onAction: () =>
                              bloc.add(const PlacesRefreshedEvent()),
                        ),
                  header: KezinTableHeader(
                    title: l10n.placesTitle,
                    description: l10n.placesDescription,
                    recordCount: failure == null ? state.totalItems : null,
                    actions: [
                      KezinButton(
                        label: l10n.placesRefresh,
                        type: KezinButtonType.text,
                        loading: refreshing,
                        onPressed: loading
                            ? null
                            : () => bloc.add(
                                const PlacesRefreshedEvent(requested: true),
                              ),
                      ),
                      if (state.canManage)
                        KezinButton(
                          label: l10n.placesAdd,
                          onPressed: () => _open(context, null),
                        ),
                    ],
                    notice: KezinBanner(title: l10n.placesArchiveNotice),
                    filters: [
                      KezinSegmentedControl(
                        segments: [
                          KezinSegment(label: l10n.placesFilterAll),
                          KezinSegment(label: l10n.placesFilterActive),
                          KezinSegment(label: l10n.placesFilterArchived),
                        ],
                        selectedIndex: _stateFilters.indexOf(query.state),
                        onChanged: (index) => bloc.add(
                          PlacesStateFilterChangedEvent(_stateFilters[index]),
                        ),
                      ),
                    ],
                    toggles: [
                      KezinCheckbox(
                        label: l10n.placesFilterNotConfirmed,
                        selection: query.notChecked90DaysOnly
                            ? KezinCheckboxSelection.checked
                            : KezinCheckboxSelection.unchecked,
                        onChanged: (only) => bloc.add(
                          PlacesNotConfirmedFilterChangedEvent(only: only),
                        ),
                      ),
                    ],
                  ),
                  columns: [
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnName,
                      width: 240,
                      flex: 1,
                      onSort: () => bloc.add(
                        const PlacesSortChangedEvent(PlaceSortKey.name),
                      ),
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(row.name),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnKind,
                      width: 128,
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(row.kind.label(l10n)),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnSubtype,
                      width: 144,
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(row.subtype.label(l10n)),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnDistrict,
                      width: 176,
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(row.district ?? ''),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnState,
                      width: 144,
                      cellBuilder: (context, row) => KezinTableCell.status(
                        KezinStatusLabel(
                          label: row.state.label(l10n),
                          tone: row.isArchived
                              ? KezinStatusTone.neutral
                              : KezinStatusTone.success,
                        ),
                      ),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnConfirmed,
                      width: 256,
                      onSort: () => bloc.add(
                        const PlacesSortChangedEvent(PlaceSortKey.checkedAt),
                      ),
                      cellBuilder: (context, row) => KezinTableCell.custom(
                        PlaceConfirmationCell(place: row),
                      ),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnUpdated,
                      width: 160,
                      onSort: () => bloc.add(
                        const PlacesSortChangedEvent(PlaceSortKey.updatedAt),
                      ),
                      cellBuilder: (context, row) =>
                          KezinTableCell.text(format.date(row.updatedAt)),
                    ),
                    KezinTableColumn<Place>(
                      label: l10n.placesColumnActions,
                      width: 368,
                      cellBuilder: (context, row) => KezinTableCell.actions([
                        KezinButton(
                          label: state.canManage
                              ? l10n.placesEdit
                              : l10n.placesView,
                          type: KezinButtonType.outlined,
                          size: KezinButtonSize.small,
                          expand: false,
                          semanticLabel: state.canManage
                              ? l10n.placesEditSemantics(row.name)
                              : l10n.placesViewSemantics(row.name),
                          onPressed: () => _open(context, row.placeId),
                        ),
                        if (state.canManage && row.isArchived)
                          KezinButton(
                            label: l10n.placesRestore,
                            type: KezinButtonType.outlined,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.placesRestoreSemantics(
                              row.name,
                            ),
                            onPressed: () =>
                                _change(context, row, PlaceState.active),
                          )
                        else if (state.canManage)
                          KezinButton(
                            label: l10n.placesArchive,
                            type: KezinButtonType.outlined,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.placesArchiveSemantics(
                              row.name,
                            ),
                            onPressed: () =>
                                _change(context, row, PlaceState.archived),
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
                          rangeLabel: l10n.placesPagination(
                            query.page,
                            state.totalPages,
                          ),
                          onChanged: (index) =>
                              bloc.add(PlacesPageChangedEvent(index + 1)),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
