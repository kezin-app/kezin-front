import 'package:equatable/equatable.dart';

/// One opening interval, `HH:mm` as the catalog gives it ("24:00" allowed).
class PlaceInterval extends Equatable {
  const PlaceInterval({required this.opens, required this.closes});

  final String opens;
  final String closes;

  @override
  List<Object?> get props => [opens, closes];
}

/// The hours of a catalog place on the event date (BRQ-04 S7.2, AC18).
class PlaceDayHours extends Equatable {
  const PlaceDayHours({
    required this.isClosed,
    this.intervals = const [],
    this.note,
  });

  final bool isClosed;
  final List<PlaceInterval> intervals;
  final String? note;

  @override
  List<Object?> get props => [isClosed, intervals, note];
}

/// The access rule of a nature place (season, entry, pass).
class PlaceAccess extends Equatable {
  const PlaceAccess({this.seasonText, this.entryText, this.passRequired});

  final String? seasonText;
  final String? entryText;
  final bool? passRequired;

  @override
  List<Object?> get props => [seasonText, entryText, passRequired];
}

/// A place card of the catalog (BRQ-04 S7.2).
class PlaceSummary extends Equatable {
  const PlaceSummary({
    required this.id,
    required this.name,
    required this.isNature,
    required this.addressText,
    this.kindLabel,
    this.district,
    this.latitude,
    this.longitude,
    this.coverUrl,
    this.coverAlt,
    this.shortDescription,
    this.hours,
    this.access,
    this.availability,
    this.checkedAt,
    this.upcomingEvents = 0,
  });

  final String id;
  final String name;

  /// "Nature" (mountains, trails, parks, lakes) against "Venues".
  final bool isNature;
  final String? kindLabel;
  final String? district;
  final String addressText;
  final double? latitude;
  final double? longitude;
  final String? coverUrl;
  final String? coverAlt;
  final String? shortDescription;
  final PlaceDayHours? hours;
  final PlaceAccess? access;

  /// `open`, `closed`, `closed_for_season` or `unknown` for the event time;
  /// null when no time was given.
  final String? availability;
  final String? checkedAt;
  final int upcomingEvents;

  /// The place is closed at the event time or for the season (BRQ-04 A19).
  bool get isClosedForEvent =>
      availability == 'closed' || availability == 'closed_for_season';

  @override
  List<Object?> get props => [
    id,
    name,
    isNature,
    kindLabel,
    district,
    addressText,
    latitude,
    longitude,
    coverUrl,
    coverAlt,
    shortDescription,
    hours,
    access,
    availability,
    checkedAt,
    upcomingEvents,
  ];
}
