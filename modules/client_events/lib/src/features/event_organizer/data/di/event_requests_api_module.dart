import 'package:client_events/src/features/event_organizer/data/api/event_requests/kezin_event_requests_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated join request client on the signed-in API client.
@module
abstract class EventRequestsApiModule {
  @lazySingleton
  KezinEventRequestsApi eventRequestsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinEventRequestsApi.new);
}
