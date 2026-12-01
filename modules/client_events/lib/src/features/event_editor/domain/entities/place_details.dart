import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:equatable/equatable.dart';

/// Place details (BRQ-04 S7.3).
class PlaceDetails extends Equatable {
  const PlaceDetails({
    required this.summary,
    this.photos = const [],
    this.description,
    this.weeklyHours = const {},
    this.howToGet,
    this.tips,
  });

  final PlaceSummary summary;
  final List<PlacePhoto> photos;
  final String? description;

  /// Intervals by weekday, 1 = Monday … 7 = Sunday; a missing day has none.
  final Map<int, List<PlaceInterval>> weeklyHours;
  final String? howToGet;
  final String? tips;

  @override
  List<Object?> get props => [
    summary,
    photos,
    description,
    weeklyHours,
    howToGet,
    tips,
  ];
}

/// A photo of a place with its alt text.
class PlacePhoto extends Equatable {
  const PlacePhoto({required this.url, this.altText});

  final String url;
  final String? altText;

  @override
  List<Object?> get props => [url, altText];
}
