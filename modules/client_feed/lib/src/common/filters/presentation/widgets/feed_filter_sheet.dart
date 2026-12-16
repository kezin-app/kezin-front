import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/helpers/filter_labels.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

/// The filter sheet (BRQ-03 S3, UX-DR3): `KezinMobileFilterPanel` in an
/// expanded `KezinBottomSheet`. Completes with the filters the person
/// applied, or null when the sheet was closed. Needs a [FilterOptionsBloc]
/// above the opener; `create` builds the bloc of the draft.
abstract final class FeedFilterSheet {
  /// Opens the sheet for the filters applied now and applies what the person
  /// chose, if it differs (the feed reloads on the `FeedFiltersBloc`).
  static Future<void> openAndApply(
    BuildContext context, {
    required FilterPanelBloc Function() create,
  }) async {
    final bloc = context.read<FeedFiltersBloc>();
    final current = bloc.state.filters;
    final applied = await show(context, initial: current, create: create);
    if (applied != null && applied != current) {
      bloc.add(FeedFiltersEvent.applied(applied));
    }
  }

  static Future<FeedFilters?> show(
    BuildContext context, {
    required FeedFilters initial,
    required FilterPanelBloc Function() create,
  }) {
    final options = context.read<FilterOptionsBloc>();
    return KezinBottomSheet.show<FeedFilters>(
      context,
      useRootNavigator: true,
      builder: (sheetContext) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: options),
          BlocProvider(
            create: (_) => create()..add(FilterPanelEvent.started(initial)),
          ),
        ],
        child: const _FeedFilterSheetBody(),
      ),
    );
  }
}

class _FeedFilterSheetBody extends StatelessWidget {
  const _FeedFilterSheetBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinBottomSheet<FeedFilters>(
      size: KezinBottomSheetSize.expanded,
      scrollable: false,
      showClose: false,
      child: BlocBuilder<FilterOptionsBloc, FilterOptionsState>(
        builder: (context, optionsState) {
          final options = optionsState.options;
          if (options == null) {
            return _OptionsState(
              failure: switch (optionsState.status) {
                ErrorStateStatus(:final failure) => failure,
                _ => null,
              },
              retrying: optionsState.isRetrying,
            );
          }
          return BlocBuilder<FilterPanelBloc, FilterPanelState>(
            builder: (context, state) {
              final draft = options.offered(state.draft);
              final count = state.count;
              final bloc = context.read<FilterPanelBloc>();
              final locale = Localizations.localeOf(context).languageCode;
              void change(FeedFilters next) =>
                  bloc.add(FilterPanelEvent.changed(next));
              final customLabel = feedDateLabel(
                l10n,
                locale,
                FeedDatePreset.custom,
                draft.customSpan,
              );
              return KezinMobileFilterPanel(
                title: l10n.filtersSheetTitle,
                resetLabel: l10n.filtersReset,
                onReset: draft.isEmpty ? null : () => change(FeedFilters.empty),
                applyLabel: count == null
                    ? l10n.filtersApply
                    : l10n.filtersApplyCount(count),
                onApply: () => Navigator.of(context).pop(draft),
                onClose: () => Navigator.of(context).pop(),
                content: KezinEventFilterContent(
                  cityTitle: l10n.filtersCityTitle,
                  cityOptions: [
                    for (final city in options.cities)
                      KezinFilterOption(id: city.id, label: city.name),
                  ],
                  selectedCityId: draft.cityId ?? options.baseCityId,
                  onCityChanged: (id) => change(
                    draft.withCity(id, baseCityId: options.baseCityId),
                  ),
                  interestsTitle: l10n.filtersInterestsTitle,
                  interestOptions: [
                    for (final category in options.categories)
                      KezinFilterOption(id: category.id, label: category.name),
                  ],
                  selectedInterestIds: draft.categoryIds.toSet(),
                  onInterestChanged: (id, selected) =>
                      change(draft.withCategory(id, selected: selected)),
                  dateTitle: l10n.filtersDateTitle,
                  dateOptions: [
                    KezinFilterOption(
                      id: FeedDatePreset.today.name,
                      label: l10n.filtersDateToday,
                    ),
                    KezinFilterOption(
                      id: FeedDatePreset.tomorrow.name,
                      label: l10n.filtersDateTomorrow,
                    ),
                    KezinFilterOption(
                      id: FeedDatePreset.weekend.name,
                      label: l10n.filtersDateWeekend,
                    ),
                    KezinFilterOption(
                      id: FeedDatePreset.custom.name,
                      label: customLabel,
                    ),
                  ],
                  selectedDateId: draft.date?.name,
                  onDateChanged: (id) => change(
                    draft.withDate(
                      FeedDatePreset.values.firstWhere((e) => e.name == id),
                    ),
                  ),
                  customDateId: FeedDatePreset.custom.name,
                  onCustomDateTap: () => _pickDates(context, draft, change),
                  languageTitle: l10n.filtersLanguageTitle,
                  languageHelper: l10n.filtersLanguageHelper,
                  languageOptions: [
                    for (final code in FeedFilters.languageCodes)
                      KezinFilterOption(
                        id: code,
                        label: feedLanguageLabel(l10n, code),
                      ),
                  ],
                  selectedLanguageIds: draft.languages.toSet(),
                  onLanguageChanged: (code, selected) =>
                      change(draft.withLanguage(code, selected: selected)),
                  freeSeatsTitle: l10n.filtersFreeSeatsTitle,
                  freeSeatsLabel: l10n.filtersFreeSeatsLabel,
                  freeSeatsDescription: l10n.filtersFreeSeatsDescription,
                  freeSeatsOnly: draft.hasFreeSeats,
                  onFreeSeatsChanged: (value) =>
                      change(draft.withFreeSeats(value: value)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _pickDates(
    BuildContext context,
    FeedFilters draft,
    void Function(FeedFilters) change,
  ) async {
    final l10n = context.l10n;
    final today = almatyNow();
    final first = DateTime.utc(today.year, today.month, today.day);
    final span = draft.customSpan;
    final range = await KezinDateRangePicker.show(
      context,
      title: l10n.filtersDateRangeTitle,
      applyLabel: l10n.filtersDateRangeApply,
      cancelLabel: l10n.filtersDateRangeCancel,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
      initialRange: span == null
          ? null
          : DateTimeRange(start: span.from, end: span.to),
      useRootNavigator: true,
    );
    if (range == null) return;
    change(
      draft.withCustomSpan(
        FeedDateSpan(
          from: DateTime.utc(
            range.start.year,
            range.start.month,
            range.start.day,
          ),
          to: DateTime.utc(range.end.year, range.end.month, range.end.day),
        ),
      ),
    );
  }
}

/// The sheet while the options load, or when they could not be loaded.
class _OptionsState extends StatelessWidget {
  const _OptionsState({required this.failure, required this.retrying});

  final Failure? failure;

  /// Retry runs: the error stays and its button shows the loading state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return const Center(
        child: KezinProgress(type: KezinProgressType.circular),
      );
    }
    final offline = failure is NoConnectionFailure;
    return KezinStateView(
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.serverError,
      title: offline ? l10n.feedOfflineTitle : l10n.filtersErrorTitle,
      description: failure.messageTextOrDefault(context),
      actionLabel: l10n.feedRetry,
      actionLoading: retrying,
      onAction: () => context.read<FilterOptionsBloc>().add(
        FilterOptionsEvent.started(
          languageCode: Localizations.localeOf(context).languageCode,
        ),
      ),
    );
  }
}
