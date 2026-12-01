import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated event-page client on the API client that sends the bearer
/// token when there is one: `events_get_event` answers a guest and a signed-in
/// user, each with its own view.
@module
abstract class EventPageApiModule {
  @lazySingleton
  KezinEventPageApi eventPageApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinEventPageApi.new);
}
