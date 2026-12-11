import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The event categories the place picker filters by (BRQ-04 S7.1), in their
/// curated order with names in the given app language.
@lazySingleton
class ListEventCategoriesUseCase
    extends UseCase<List<CatalogCategory>, String> {
  ListEventCategoriesUseCase(this._catalogs);

  final CatalogRepository _catalogs;

  @override
  FutureEither<List<CatalogCategory>> call(String params) =>
      _catalogs.categories(languageCode: params);
}
