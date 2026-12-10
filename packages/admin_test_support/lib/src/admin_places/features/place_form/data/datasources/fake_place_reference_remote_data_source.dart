// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart' show CatalogItem;
import 'package:admin_places/src/features/place_form/data/datasources/place_reference_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';

/// A seeded test double for the catalogs and the address search: Almaty with
/// its districts, a few event categories and a handful of known places.
class FakePlaceReferenceRemoteDataSource
    implements PlaceReferenceRemoteDataSource {
  FakePlaceReferenceRemoteDataSource()
    : this.withDelay(delay: const Duration(milliseconds: 200));

  FakePlaceReferenceRemoteDataSource.withDelay({this.delay = Duration.zero});

  final Duration delay;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const citiesOp = 'place_reference.cities';
  static const districtsOp = 'place_reference.districts';
  static const categoriesOp = 'place_reference.categories';
  static const searchOp = 'place_reference.search';

  static const districtNames = [
    'Almalinsky',
    'Auezovsky',
    'Bostandyksky',
    'Zhetysusky',
    'Medeusky',
    'Nauryzbaysky',
  ];

  static const categoryNames = [
    'Hiking',
    'Board games',
    'Sports',
    'Coffee and talk',
    'Creative workshops',
  ];

  static const _places = [
    PlaceGeoMatch(
      name: 'Big Almaty Lake',
      address: 'Big Almaty Lake, Almaty',
      latitude: 43.0524,
      longitude: 76.9856,
    ),
    PlaceGeoMatch(
      name: 'Kok-Tobe',
      address: 'Kok-Tobe hill, Almaty',
      latitude: 43.2309,
      longitude: 76.9733,
    ),
    PlaceGeoMatch(
      name: 'Panfilov Park',
      address: 'Panfilov Park, Almaty',
      latitude: 43.2593,
      longitude: 76.9560,
    ),
    PlaceGeoMatch(
      name: 'Dostyk Avenue 120',
      address: 'Dostyk Ave 120, Almaty',
      latitude: 43.2387,
      longitude: 76.9558,
    ),
  ];

  /// The id the fake gives the district named [name].
  static String districtId(String name) => 'district-$name';

  /// The id the fake gives the category named [name].
  static String categoryId(String name) =>
      'category-${name.toLowerCase().replaceAll(' ', '-')}';

  @override
  Future<List<CatalogItem>> cities() async {
    await _wait(citiesOp);
    return [FakePlaceCatalog.almaty];
  }

  @override
  Future<List<CatalogItem>> districts(String cityId) async {
    await _wait(districtsOp);
    if (cityId != FakePlaceCatalog.cityId) return const [];
    return [
      for (final name in districtNames)
        CatalogItem(id: districtId(name), name: name),
    ];
  }

  @override
  Future<List<CatalogItem>> categories() async {
    await _wait(categoriesOp);
    return [
      for (final name in categoryNames)
        CatalogItem(id: categoryId(name), name: name),
    ];
  }

  @override
  Future<List<PlaceGeoMatch>> searchLocations(String query) async {
    await _wait(searchOp);
    final needle = query.toLowerCase();
    return [
      for (final place in _places)
        if (place.name.toLowerCase().contains(needle) ||
            place.address.toLowerCase().contains(needle))
          place,
    ];
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }
}
