import 'package:client_feed/src/common/feed_mode/data/api/feed_mode_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated settings client on the API client that sends the bearer
/// token: the feed mode of a signed-in user.
@module
abstract class FeedModeApiModule {
  @lazySingleton
  FeedModeApi feedModeApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(FeedModeApi.new);
}
