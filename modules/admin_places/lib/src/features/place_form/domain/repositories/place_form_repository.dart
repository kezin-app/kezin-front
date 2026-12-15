import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:core/core.dart';

abstract interface class PlaceFormRepository {
  /// `admin_places_get_place`.
  FutureEither<PlaceDetails> get(String placeId);

  /// `admin_places_create_place`.
  FutureEither<PlaceDetails> create(PlaceDraft draft);

  /// `admin_places_update_place`: a full replacement of the version
  /// [revision] names. It fails with `PLACE_CHANGED` when the place has been
  /// changed since.
  FutureEither<PlaceDetails> update(PlaceRevision revision, PlaceDraft draft);

  /// The cities, the districts of the first city and the event categories.
  FutureEither<PlaceCatalog> catalog();

  /// Looks an address or a place name up for the map point.
  FutureEither<List<PlaceLocation>> searchLocations(String query);
}
