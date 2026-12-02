import 'package:client_events/src/features/event_editor/data/api/event_cancel/kezin_event_cancel_api.dart';
import 'package:injectable/injectable.dart';

/// The `events_cancel_event` operation of the generated `/v1` client.
abstract interface class EventCancelRemoteDataSource {
  Future<EventCancelResponse> cancel(String eventId, EventCancelRequest body);
}

@Singleton(as: EventCancelRemoteDataSource)
class EventCancelRemoteDataSourceImpl implements EventCancelRemoteDataSource {
  EventCancelRemoteDataSourceImpl(this._api);

  final KezinEventCancelApi _api;

  @override
  Future<EventCancelResponse> cancel(String eventId, EventCancelRequest body) =>
      _api.events.eventsCancelEvent(eventId: eventId, body: body);
}
