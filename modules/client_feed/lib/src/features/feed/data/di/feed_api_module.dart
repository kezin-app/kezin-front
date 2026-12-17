import 'package:client_feed/src/features/feed/data/api/feed_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated feed client on the API client that sends the bearer token
/// when there is one: `events_list_feed` answers a guest and a signed-in
/// user, each with its own card page.
@module
abstract class FeedApiModule {
  @lazySingleton
  FeedApi feedApi(@Named('protectedApiClient') ApiClient apiClient) =>
      apiClient.createGeneratedClient(FeedApi.new);
}
