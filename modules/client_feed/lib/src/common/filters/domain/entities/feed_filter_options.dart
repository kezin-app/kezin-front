import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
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

  /// [filters] without a city or interests the catalogs no longer offer.
  /// Filters saved on the device can outlive a catalog entry; the sheet
  /// shows only what can be chosen now.
  FeedFilters offered(FeedFilters filters) {
    final cityId = filters.cityId;
    final cityGone = cityId != null && !cities.any((city) => city.id == cityId);
    final categoryIds = [
      for (final id in filters.categoryIds)
        if (categories.any((category) => category.id == id)) id,
    ];
    if (!cityGone && categoryIds.length == filters.categoryIds.length) {
      return filters;
    }
    return filters.copyWith(
      cityId: cityGone ? () => null : null,
      categoryIds: categoryIds,
    );
  }

  @override
  List<Object?> get props => [cities, categories, baseCityId];
}
