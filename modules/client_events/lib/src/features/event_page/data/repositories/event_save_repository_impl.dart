import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_save_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventSaveRepository)
class EventSaveRepositoryImpl implements EventSaveRepository {
  EventSaveRepositoryImpl(this._api);

  final KezinEventPageApi _api;

  @override
  FutureEither<bool> setSaved(String eventId, {required bool saved}) async {
    try {
      final response = saved
          ? await _api.events.eventsSaveEvent(eventId: eventId)
          : await _api.events.eventsUnsaveEvent(eventId: eventId);
      return Right(response.isSaved);
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.setSaved'));
      }
      // A response that does not match the contract.
      return Left(InvalidResponseFailure(source: '$runtimeType.setSaved'));
    }
  }
}
