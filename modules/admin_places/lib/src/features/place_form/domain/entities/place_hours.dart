import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';
import 'package:equatable/equatable.dart';

enum PlaceWeekday {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday,
}

/// One opening interval in local time (Asia/Almaty), `HH:mm`. A closing time
/// before the opening time means after midnight (`AdminPlaceInterval`).
class PlaceInterval extends Equatable {
  const PlaceInterval({required this.opens, required this.closes});

  final String opens;
  final String closes;

  static final _pattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  /// Whether both times are `HH:mm` and differ.
  bool get isValid =>
      _pattern.hasMatch(opens) && _pattern.hasMatch(closes) && opens != closes;

  @override
  List<Object?> get props => [opens, closes];
}

/// The weekly opening hours of a venue; a day with no interval is closed.
class PlaceHours extends Equatable {
  const PlaceHours({this.days = const {}});

  static const empty = PlaceHours();

  final Map<PlaceWeekday, List<PlaceInterval>> days;

  List<PlaceInterval> of(PlaceWeekday day) => days[day] ?? const [];

  /// Whether at least one day has an interval.
  bool get hasAnyInterval => days.values.any((list) => list.isNotEmpty);

  PlaceHours withDay(PlaceWeekday day, List<PlaceInterval> intervals) =>
      PlaceHours(days: {...days, day: intervals});

  @override
  List<Object?> get props => [
    [
      for (final day in PlaceWeekday.values) [day, ...of(day)],
    ],
  ];
}

/// A date on which the hours differ from the week: closed, or other
/// intervals, with a note (`AdminPlaceHoursException`).
class PlaceHoursException extends Equatable {
  const PlaceHoursException({
    required this.date,
    this.isClosed = true,
    this.intervals = const [],
    this.note = PlaceText.empty,
  });

  /// `YYYY-MM-DD`.
  final String date;
  final bool isClosed;
  final List<PlaceInterval> intervals;
  final PlaceText note;

  @override
  List<Object?> get props => [date, isClosed, intervals, note];
}

/// The access rules of a nature place (`AdminPlaceAccess`): the season, the
/// entry and whether a pass is required (BRQ-04 4.7).
class PlaceAccess extends Equatable {
  const PlaceAccess({
    this.seasonText = PlaceText.empty,
    this.seasonStart,
    this.seasonEnd,
    this.entryText = PlaceText.empty,
    this.passRequired = false,
  });

  static const empty = PlaceAccess();

  final PlaceText seasonText;

  /// `MM-DD`, with [seasonEnd]; both or neither.
  final String? seasonStart;
  final String? seasonEnd;
  final PlaceText entryText;
  final bool passRequired;

  @override
  List<Object?> get props => [
    seasonText,
    seasonStart,
    seasonEnd,
    entryText,
    passRequired,
  ];
}
