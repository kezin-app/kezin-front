import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';

/// The date choices of the filters (BRQ-03 S3): a preset that follows the
/// calendar, or the person's own dates.
enum FeedDatePreset { today, tomorrow, weekend, custom }

/// A range of calendar dates (Asia/Almaty), both ends included.
class FeedDateSpan extends Equatable {
  const FeedDateSpan({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  @override
  List<Object?> get props => [from, to];
}

/// The filters of the feed and search (BRQ-03 S3): city, interests, date,
/// event language and "Has free seats". There is no gender or age filter
/// (R5). [cityId] is null while the person has not chosen another city than
/// the one the feed already uses.
class FeedFilters extends Equatable {
  const FeedFilters({
    this.cityId,
    this.categoryIds = const [],
    this.date,
    this.customSpan,
    this.languages = const [],
    this.hasFreeSeats = false,
  });

  /// Event languages the filter offers (`SpokenLanguage` without `other`).
  static const languageCodes = ['kk', 'ru', 'en'];

  /// Nothing is filtered.
  static const empty = FeedFilters();

  final String? cityId;
  final List<String> categoryIds;
  final FeedDatePreset? date;

  /// The own dates, when [date] is [FeedDatePreset.custom].
  final FeedDateSpan? customSpan;
  final List<String> languages;
  final bool hasFreeSeats;

  bool get isEmpty => this == empty;

  /// The number the filter button shows and the chips list (BRQ-03 S3 step
  /// 3): one for the city, one for the date, one for the free seats, one
  /// per interest and per language.
  int get activeCount =>
      (cityId == null ? 0 : 1) +
      categoryIds.length +
      (date == null ? 0 : 1) +
      languages.length +
      (hasFreeSeats ? 1 : 0);

  FeedFilters copyWith({
    String? Function()? cityId,
    List<String>? categoryIds,
    FeedDatePreset? Function()? date,
    FeedDateSpan? Function()? customSpan,
    List<String>? languages,
    bool? hasFreeSeats,
  }) => FeedFilters(
    cityId: cityId == null ? this.cityId : cityId(),
    categoryIds: categoryIds ?? this.categoryIds,
    date: date == null ? this.date : date(),
    customSpan: customSpan == null ? this.customSpan : customSpan(),
    languages: languages ?? this.languages,
    hasFreeSeats: hasFreeSeats ?? this.hasFreeSeats,
  );

  /// Chooses [id] as the city; the city the feed already uses ([baseCityId])
  /// is no filter.
  FeedFilters withCity(String id, {required String? baseCityId}) => copyWith(
    cityId: () => id == baseCityId ? null : id,
  );

  /// Adds or removes the interest [id].
  FeedFilters withCategory(String id, {required bool selected}) => copyWith(
    categoryIds: [
      for (final existing in categoryIds)
        if (existing != id) existing,
      if (selected) id,
    ],
  );

  /// Adds or removes the event language [code], in the order of
  /// [languageCodes].
  FeedFilters withLanguage(String code, {required bool selected}) => copyWith(
    languages: [
      for (final known in languageCodes)
        if (known == code ? selected : languages.contains(known)) known,
    ],
  );

  /// Chooses a date preset other than [FeedDatePreset.custom].
  FeedFilters withDate(FeedDatePreset preset) =>
      copyWith(date: () => preset, customSpan: () => null);

  /// Chooses the person's own dates.
  FeedFilters withCustomSpan(FeedDateSpan span) =>
      copyWith(date: () => FeedDatePreset.custom, customSpan: () => span);

  FeedFilters withFreeSeats({required bool value}) =>
      copyWith(hasFreeSeats: value);

  /// The filters as request values at [now] (Asia/Almaty wall clock).
  FeedQuery toQuery(DateTime now) {
    final span = _span(now);
    return FeedQuery(
      categoryIds: categoryIds,
      dateFrom: span == null ? null : formatDate(span.from),
      dateTo: span == null ? null : formatDate(span.to),
      languages: languages,
      hasFreeSeats: hasFreeSeats,
    );
  }

  FeedDateSpan? _span(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    return switch (date) {
      null => null,
      FeedDatePreset.today => FeedDateSpan(from: today, to: today),
      FeedDatePreset.tomorrow => FeedDateSpan(
        from: today.add(const Duration(days: 1)),
        to: today.add(const Duration(days: 1)),
      ),
      FeedDatePreset.weekend => _weekend(today),
      FeedDatePreset.custom => customSpan,
    };
  }

  /// This weekend: Saturday and Sunday of the week, or what is left of them.
  static FeedDateSpan _weekend(DateTime today) {
    final toSunday = DateTime.sunday - today.weekday;
    final sunday = today.add(Duration(days: toSunday));
    final saturday = sunday.subtract(const Duration(days: 1));
    return FeedDateSpan(
      from: today.isAfter(saturday) ? today : saturday,
      to: sunday,
    );
  }

  /// `YYYY-MM-DD` of a calendar date.
  static String formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [
    cityId,
    categoryIds,
    date,
    customSpan,
    languages,
    hasFreeSeats,
  ];
}

/// The filters as the feed, the search and the count send them.
class FeedQuery extends Equatable {
  const FeedQuery({
    this.categoryIds = const [],
    this.dateFrom,
    this.dateTo,
    this.languages = const [],
    this.hasFreeSeats = false,
  });

  final List<String> categoryIds;
  final String? dateFrom;
  final String? dateTo;
  final List<String> languages;
  final bool hasFreeSeats;

  @override
  List<Object?> get props => [
    categoryIds,
    dateFrom,
    dateTo,
    languages,
    hasFreeSeats,
  ];
}

/// "Now" on the wall clock of Almaty (UTC+5, no daylight saving).
DateTime almatyNow() => clock.now().toUtc().add(const Duration(hours: 5));
