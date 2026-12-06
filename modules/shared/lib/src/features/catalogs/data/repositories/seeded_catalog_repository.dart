import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/src/features/catalogs/domain/entities/catalog_category.dart';
import 'package:shared/src/features/catalogs/domain/entities/catalog_city.dart';
import 'package:shared/src/features/catalogs/domain/repositories/catalog_repository.dart';

/// INTERIM: stands in for the catalogs API until the backend catalogs
/// module exists (Story 101.3, D2). It returns the backend seed
/// (`backend/seed/catalogs/{city,categories}.json`): Almaty as the only and
/// default city, and the categories, currently none. Ids are the
/// backend's: uuid5 of the URL namespace and
/// `kezin:catalogs:<kind>:<slug>`. Names fall back to Russian.
class SeededCatalogRepository implements CatalogRepository {
  const SeededCatalogRepository();

  static const _fallbackLanguage = 'ru';

  /// uuid5(NAMESPACE_URL, `kezin:catalogs:city:almaty`).
  static const almatyId = '2a28dc09-fb56-53ec-ad97-5bca5d84256a';

  static const _cities = [
    _SeedItem(
      id: almatyId,
      slug: 'almaty',
      names: {'ru': 'Алматы', 'kk': 'Алматы', 'en': 'Almaty'},
    ),
  ];

  /// `categories.json` of the seed is empty.
  static const List<_SeedItem> _categories = [];

  @override
  FutureEither<List<CatalogCity>> cities({
    required String languageCode,
  }) async => Right([
    for (final city in _cities)
      CatalogCity(
        id: city.id,
        slug: city.slug,
        name: city.name(languageCode),
        isDefault: city.id == almatyId,
      ),
  ]);

  @override
  FutureEither<List<CatalogCategory>> categories({
    required String languageCode,
  }) async => Right([
    for (final (index, category) in _categories.indexed)
      CatalogCategory(
        id: category.id,
        slug: category.slug,
        name: category.name(languageCode),
        position: index,
      ),
  ]);
}

class _SeedItem {
  const _SeedItem({required this.id, required this.slug, required this.names});

  final String id;
  final String slug;
  final Map<String, String> names;

  String name(String languageCode) =>
      names[languageCode] ??
      names[SeededCatalogRepository._fallbackLanguage] ??
      slug;
}
