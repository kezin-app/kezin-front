import 'package:client_events/src/features/event_editor/data/api/event_publish/event_publish_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated publish client on the signed-in API client.
@module
abstract class EventPublishApiModule {
  @lazySingleton
  EventPublishApi eventPublishApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(EventPublishApi.new);
}
