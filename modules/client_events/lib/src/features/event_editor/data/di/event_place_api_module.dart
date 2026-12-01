import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated places client on the API client that sends the bearer
/// token when there is one.
@module
abstract class EventPlaceApiModule {
  @lazySingleton
  KezinEventPlacesApi eventPlacesApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinEventPlacesApi.new);
}
