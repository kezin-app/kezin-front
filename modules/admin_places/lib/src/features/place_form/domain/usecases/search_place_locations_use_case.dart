import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Looks an address or a place name up so the form can take the map point
/// from the match (BRQ-13 S6 step 1; BRQ-14 S3). A query shorter than two
/// characters finds nothing and makes no request.
@lazySingleton
class SearchPlaceLocationsUseCase extends UseCase<List<PlaceLocation>, String> {
  SearchPlaceLocationsUseCase(this._repository);

  static const minQueryLength = 2;

  final PlaceFormRepository _repository;

  @override
  FutureEither<List<PlaceLocation>> call(String params) async {
    final query = params.trim();
    if (query.length < minQueryLength) return const Right([]);
    return _repository.searchLocations(query);
  }
}
