import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What the filter sheet offers: the cities and interests of the catalogs
/// and the city the feed uses when none is chosen.
class FeedFilterOptions extends Equatable {
  const FeedFilterOptions({
    required this.cities,
    required this.categories,
    required this.baseCityId,
  });

  final List<CatalogCity> cities;
  final List<CatalogCategory> categories;

  /// The guest's city, else the default city (Almaty).
  final String? baseCityId;

  @override
  List<Object?> get props => [cities, categories, baseCityId];
}
