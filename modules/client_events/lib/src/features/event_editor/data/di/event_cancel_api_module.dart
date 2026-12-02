import 'package:client_events/src/features/event_editor/data/api/event_cancel/kezin_event_cancel_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated cancel client on the signed-in API client.
@module
abstract class EventCancelApiModule {
  @lazySingleton
  KezinEventCancelApi eventCancelApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinEventCancelApi.new);
}
