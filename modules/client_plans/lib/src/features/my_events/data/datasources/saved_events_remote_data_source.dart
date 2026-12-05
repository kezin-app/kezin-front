import 'package:client_plans/src/common/plans/data/api/kezin_plans_api.dart';
import 'package:injectable/injectable.dart';

/// The saved-events operations of the generated `/v1` client (Q-SAVE).
abstract interface class SavedEventsRemoteDataSource {
  Future<EventViewerCardPageResponse> listSaved();
  Future<void> save(String eventId);
  Future<void> unsave(String eventId);
}

@Singleton(as: SavedEventsRemoteDataSource)
class SavedEventsRemoteDataSourceImpl implements SavedEventsRemoteDataSource {
  SavedEventsRemoteDataSourceImpl(this._api);

  final KezinPlansApi _api;

  /// Newest saved first: sort by save time, descending; one page of 100.
  @override
  Future<EventViewerCardPageResponse> listSaved() =>
      _api.events.eventsListSavedEvents(
        sortKey: 'created_at',
        sortingMethod: EventsListSavedEventsSortingMethod.desc,
        limit: 100,
      );

  @override
  Future<void> save(String eventId) =>
      _api.events.eventsSaveEvent(eventId: eventId);

  @override
  Future<void> unsave(String eventId) =>
      _api.events.eventsUnsaveEvent(eventId: eventId);
}
