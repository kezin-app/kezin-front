import 'package:client_events/src/features/event_editor/data/api/event_publish/kezin_event_publish_api.dart';
import 'package:injectable/injectable.dart';

/// The `events_create_event` operation of the generated `/v1` client.
abstract interface class EventPublishRemoteDataSource {
  Future<EventPublishResponse> create(EventCreateRequest request);
}

@Singleton(as: EventPublishRemoteDataSource)
class EventPublishRemoteDataSourceImpl implements EventPublishRemoteDataSource {
  EventPublishRemoteDataSourceImpl(this._api);

  final KezinEventPublishApi _api;

  @override
  Future<EventPublishResponse> create(EventCreateRequest request) =>
      _api.events.eventsCreateEvent(body: request);
}
