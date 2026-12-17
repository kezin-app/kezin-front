import 'package:client_events/src/features/event_editor/data/api/event_media/event_media_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated media client on the signed-in API client.
@module
abstract class EventMediaApiModule {
  @lazySingleton
  EventMediaApi eventMediaApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(EventMediaApi.new);
}
