import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:core/core.dart';

/// `places_list_places`: the popular places of a city (BRQ-04 S7, R13).
abstract interface class PopularPlacesRepository {
  /// The most places asked for at once.
  static const limit = 6;

  /// The first [limit] places by popularity; [cityId] is the guest's device
  /// city, or null for the profile city or the default city.
  FutureEither<List<PopularPlace>> list({String? cityId});
}
