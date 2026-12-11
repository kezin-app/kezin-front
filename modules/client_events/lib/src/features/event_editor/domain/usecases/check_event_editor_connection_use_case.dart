import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "Retry" on the offline banner of the editor (BRQ-04 A21): asks for the
/// categories again. An answer means the network is back and gives the
/// categories the editor may have opened without.
@lazySingleton
class CheckEventEditorConnectionUseCase
    extends UseCase<List<CatalogCategory>, String> {
  CheckEventEditorConnectionUseCase(this._catalogs);

  final CatalogRepository _catalogs;

  @override
  FutureEither<List<CatalogCategory>> call(String languageCode) =>
      _catalogs.categories(languageCode: languageCode);
}
