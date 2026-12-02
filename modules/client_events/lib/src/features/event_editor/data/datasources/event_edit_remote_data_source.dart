import 'package:client_events/src/features/event_editor/data/api/event_edit/kezin_event_edit_api.dart';
import 'package:injectable/injectable.dart';

/// The edit operations of the generated `/v1` client.
abstract interface class EventEditRemoteDataSource {
  Future<EventEditView> get(String eventId);

  Future<EventUpdateResponse> update(String eventId, EventUpdateRequest body);
}

@Singleton(as: EventEditRemoteDataSource)
class EventEditRemoteDataSourceImpl implements EventEditRemoteDataSource {
  EventEditRemoteDataSourceImpl(this._api);

  final KezinEventEditApi _api;

  @override
  Future<EventEditView> get(String eventId) =>
      _api.events.eventsGetEvent(eventId: eventId);

  @override
  Future<EventUpdateResponse> update(String eventId, EventUpdateRequest body) =>
      _api.events.eventsUpdateEvent(eventId: eventId, body: body);
}
