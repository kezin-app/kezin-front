import 'package:client_feed/src/common/feed_mode/data/api/kezin_feed_mode_api.dart';
import 'package:injectable/injectable.dart';

/// `users_get_settings` and `users_update_settings`, reduced to `feed_mode`.
abstract interface class FeedModeRemoteDataSource {
  Future<String> readFeedMode();

  Future<String> writeFeedMode(String value);
}

@Singleton(as: FeedModeRemoteDataSource)
class FeedModeRemoteDataSourceImpl implements FeedModeRemoteDataSource {
  FeedModeRemoteDataSourceImpl(this._api);

  final KezinFeedModeApi _api;

  @override
  Future<String> readFeedMode() async =>
      (await _api.users.usersGetSettings()).feedMode;

  @override
  Future<String> writeFeedMode(String value) async =>
      (await _api.users.usersUpdateSettings(
        body: UserSettingsUpdateRequest(feedMode: value),
      )).feedMode;
}
