import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The catalogs of cities and categories, read by the registration and
/// later the feed. INTERIM: the seeded catalogs until the backend catalogs
/// module exists (Story 101.3, D2).
@module
abstract class CatalogModule {
  @lazySingleton
  CatalogRepository catalogRepository() => const SeededCatalogRepository();
}
