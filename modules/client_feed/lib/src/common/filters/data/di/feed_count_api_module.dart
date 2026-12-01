import 'package:client_feed/src/common/filters/data/api/kezin_feed_count_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated count client on the API client that sends the bearer token
/// when there is one: `events_count_feed` answers a guest and a user.
@module
abstract class FeedCountApiModule {
  @lazySingleton
  KezinFeedCountApi feedCountApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinFeedCountApi.new);
}
