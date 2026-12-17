import 'package:client_events/src/features/event_editor/data/api/event_author/event_author_api.dart';
import 'package:injectable/injectable.dart';

/// The `users_get_public_profile` operation of the generated `/v1` client.
abstract interface class EventAuthorRemoteDataSource {
  Future<EventAuthorProfile> getProfile(String userId);
}

@Singleton(as: EventAuthorRemoteDataSource)
class EventAuthorRemoteDataSourceImpl implements EventAuthorRemoteDataSource {
  EventAuthorRemoteDataSourceImpl(this._api);

  final EventAuthorApi _api;

  @override
  Future<EventAuthorProfile> getProfile(String userId) =>
      _api.users.usersGetPublicProfile(userId: userId);
}
