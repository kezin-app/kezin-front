import 'package:client_events/src/features/event_editor/data/api/event_author/event_author_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated author client on the API client that sends the bearer
/// token.
@module
abstract class EventAuthorApiModule {
  @lazySingleton
  EventAuthorApi eventAuthorApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(EventAuthorApi.new);
}
