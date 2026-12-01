import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

abstract interface class PlaceRepository {
  /// `admin_places_list_places`.
  FutureEither<PlacePage> list(PlaceListQuery query);

  /// `admin_places_archive_place` or `admin_places_restore_place`.
  FutureEither<Unit> changeState(PlaceStateChange change);
}
