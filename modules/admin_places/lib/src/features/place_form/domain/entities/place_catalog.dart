import 'package:equatable/equatable.dart';

/// An item of the reference data a place points to: a city, a district or an
/// event category.
class PlaceCatalogItem extends Equatable {
  const PlaceCatalogItem({required this.id, required this.name});

  final String id;

  /// Localized by the server for the interface language.
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// The choices the place form offers.
class PlaceCatalog extends Equatable {
  const PlaceCatalog({
    required this.cities,
    required this.districts,
    required this.categories,
  });

  static const empty = PlaceCatalog(cities: [], districts: [], categories: []);

  final List<PlaceCatalogItem> cities;

  /// The districts of the first city.
  final List<PlaceCatalogItem> districts;
  final List<PlaceCatalogItem> categories;

  @override
  List<Object?> get props => [cities, districts, categories];
}

/// A place found by the address search that the point is taken from.
class PlaceLocation extends Equatable {
  const PlaceLocation({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [name, address, latitude, longitude];
}
