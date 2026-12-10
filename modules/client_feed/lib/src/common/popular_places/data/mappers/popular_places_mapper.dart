import 'package:client_feed/src/common/popular_places/data/api/kezin_popular_places_api.dart'
    as api;
import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';

extension PlaceCardPageResponseMapper on api.PlaceCardPageResponse {
  List<PopularPlace> toEntities() => [
    for (final card in items) card.toEntity(),
  ];
}

extension on api.PlaceCard {
  PopularPlace toEntity() => PopularPlace(
    id: placeId,
    name: name,
    kindLabel: kindLabel,
    address: address?.text,
    description: shortDescription,
    coverUrl: cover?.url,
    coverAlt: cover?.altText,
    upcomingEventsCount: upcomingEventsCount,
  );
}
