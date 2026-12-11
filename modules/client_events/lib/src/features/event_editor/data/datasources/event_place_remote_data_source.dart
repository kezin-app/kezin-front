import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart';
import 'package:injectable/injectable.dart';

/// The place, place events and address operations of the generated `/v1` client.
abstract interface class EventPlaceRemoteDataSource {
  Future<PlaceCardPage> listPlaces({
    String? query,
    String? categoryId,
    String? startAt,
    String? endAt,
  });

  Future<PlaceDetail> getPlace(
    String placeId, {
    String? startAt,
    String? endAt,
  });

  Future<EventViewerCardPage> listPlaceEvents(
    String placeId, {
    required int page,
    required int limit,
  });

  Future<GeoAddressPage> searchAddresses(String query);
}

@Singleton(as: EventPlaceRemoteDataSource)
class EventPlaceRemoteDataSourceImpl implements EventPlaceRemoteDataSource {
  EventPlaceRemoteDataSourceImpl(this._api);

  final KezinEventPlacesApi _api;

  @override
  Future<PlaceCardPage> listPlaces({
    String? query,
    String? categoryId,
    String? startAt,
    String? endAt,
  }) => _api.places.placesListPlaces(
    q: query,
    categoryId: categoryId,
    startAt: startAt,
    endAt: endAt,
    limit: 100,
  );

  @override
  Future<PlaceDetail> getPlace(
    String placeId, {
    String? startAt,
    String? endAt,
  }) => _api.places.placesGetPlace(
    placeId: placeId,
    startAt: startAt,
    endAt: endAt,
  );

  @override
  Future<EventViewerCardPage> listPlaceEvents(
    String placeId, {
    required int page,
    required int limit,
  }) => _api.events.eventsListPlaceEvents(
    placeId: placeId,
    pageNumber: page,
    limit: limit,
  );

  @override
  Future<GeoAddressPage> searchAddresses(String query) =>
      _api.geo.geoSearchAddresses(q: query, limit: 10);
}
