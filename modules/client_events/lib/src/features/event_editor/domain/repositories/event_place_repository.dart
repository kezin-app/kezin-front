import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:core/core.dart';

/// Places of the catalog and the address search (`places_list_places`,
/// `places_get_place`, `geo_search_addresses`).
abstract interface class EventPlaceRepository {
  /// Popular places, optionally searched by [query] (2+ characters),
  /// narrowed to [categoryId] and judged against the event time.
  FutureEither<List<PlaceSummary>> listPlaces({
    String? query,
    String? categoryId,
    DateTime? startAt,
    DateTime? endAt,
  });

  FutureEither<PlaceDetails> getPlace(
    String placeId, {
    DateTime? startAt,
    DateTime? endAt,
  });

  FutureEither<List<AddressSuggestion>> searchAddresses(String query);
}
