import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart';
import 'package:injectable/injectable.dart';

/// The `events_get_event` operation of the generated `/v1` client.
abstract interface class EventPageRemoteDataSource {
  Future<EventDetailResponse> getEvent(String eventId);
}

@Singleton(as: EventPageRemoteDataSource)
class EventPageRemoteDataSourceImpl implements EventPageRemoteDataSource {
  EventPageRemoteDataSourceImpl(this._api);

  final KezinEventPageApi _api;

  @override
  Future<EventDetailResponse> getEvent(String eventId) =>
      _api.events.eventsGetEvent(eventId: eventId);
}
