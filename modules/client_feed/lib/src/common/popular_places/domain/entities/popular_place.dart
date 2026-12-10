import 'package:equatable/equatable.dart';

/// A place of the catalog in the "Popular places" of an empty city (BRQ-03
/// A12, BRQ-04 S7).
class PopularPlace extends Equatable {
  const PopularPlace({
    required this.id,
    required this.name,
    this.kindLabel,
    this.address,
    this.description,
    this.coverUrl,
    this.coverAlt,
    this.upcomingEventsCount,
  });

  final String id;
  final String name;

  /// For example "Nature · park", in the interface language.
  final String? kindLabel;
  final String? address;
  final String? description;
  final String? coverUrl;
  final String? coverAlt;

  /// Upcoming events at the place; null when the server does not say.
  final int? upcomingEventsCount;

  @override
  List<Object?> get props => [
    id,
    name,
    kindLabel,
    address,
    description,
    coverUrl,
    coverAlt,
    upcomingEventsCount,
  ];
}
