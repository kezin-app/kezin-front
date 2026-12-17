import 'package:client_events/src/features/event_editor/data/api/event_edit/event_edit_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated edit client on the signed-in API client.
@module
abstract class EventEditApiModule {
  @lazySingleton
  EventEditApi eventEditApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(EventEditApi.new);
}
