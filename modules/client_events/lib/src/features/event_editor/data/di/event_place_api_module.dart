import 'package:client_events/src/features/event_editor/data/api/event_places/event_places_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated places client on the API client that sends the bearer
/// token when there is one.
@module
abstract class EventPlaceApiModule {
  @lazySingleton
  EventPlacesApi eventPlacesApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(EventPlacesApi.new);
}
