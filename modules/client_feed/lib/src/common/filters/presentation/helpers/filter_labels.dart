import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filter_options.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/helpers/active_filter_chip.dart';
import 'package:intl/intl.dart';

/// The label of a date preset; the own dates show their range.
String feedDateLabel(
  ClientFeedLocalizations l10n,
  String locale,
  FeedDatePreset preset,
  FeedDateSpan? span,
) => switch (preset) {
  FeedDatePreset.today => l10n.filtersDateToday,
  FeedDatePreset.tomorrow => l10n.filtersDateTomorrow,
  FeedDatePreset.weekend => l10n.filtersDateWeekend,
  FeedDatePreset.custom =>
    span == null
        ? l10n.filtersDateCustom
        : feedDateSpanLabel(l10n, locale, span),
};

/// "5 Dec – 8 Dec" (one date when both ends are the same day).
String feedDateSpanLabel(
  ClientFeedLocalizations l10n,
  String locale,
  FeedDateSpan span,
) {
  final format = DateFormat.MMMd(locale);
  final from = format.format(span.from);
  if (span.from == span.to) return from;
  return l10n.filtersDateRange(from, format.format(span.to));
}

/// The label of an event language code.
String feedLanguageLabel(ClientFeedLocalizations l10n, String code) =>
    switch (code) {
      'kk' => l10n.filtersLanguageKk,
      'ru' => l10n.filtersLanguageRu,
      _ => l10n.filtersLanguageEn,
    };

/// The active filters as removable chips, in the order of the sheet.
List<ActiveFilterChip> activeFilterChips({
  required FeedFilters filters,
  required FeedFilterOptions? options,
  required ClientFeedLocalizations l10n,
  required String locale,
}) {
  final cityId = filters.cityId;
  final date = filters.date;
  return [
    if (cityId != null)
      ActiveFilterChip(
        label:
            options?.cities
                .where((city) => city.id == cityId)
                .firstOrNull
                ?.name ??
            l10n.filtersChipCity,
        without: filters.copyWith(cityId: () => null),
      ),
    for (final id in filters.categoryIds)
      ActiveFilterChip(
        label:
            options?.categories
                .where((category) => category.id == id)
                .firstOrNull
                ?.name ??
            l10n.filtersChipInterest,
        without: filters.withCategory(id, selected: false),
      ),
    if (date != null)
      ActiveFilterChip(
        label: feedDateLabel(l10n, locale, date, filters.customSpan),
        without: filters.copyWith(date: () => null, customSpan: () => null),
      ),
    for (final code in filters.languages)
      ActiveFilterChip(
        label: feedLanguageLabel(l10n, code),
        without: filters.withLanguage(code, selected: false),
      ),
    if (filters.hasFreeSeats)
      ActiveFilterChip(
        label: l10n.filtersChipFreeSeats,
        without: filters.withFreeSeats(value: false),
      ),
  ];
}
