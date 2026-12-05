import 'package:client_plans/src/features/my_events/data/datasources/saved_events_remote_data_source.dart';
import 'package:client_plans/src/features/my_events/data/mappers/saved_event_mapper.dart';
import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/domain/repositories/saved_events_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: SavedEventsRepository)
class SavedEventsRepositoryImpl implements SavedEventsRepository {
  SavedEventsRepositoryImpl(this._remote);

  final SavedEventsRemoteDataSource _remote;

  @override
  FutureEither<List<SavedEvent>> listSaved() async {
    try {
      final page = await _remote.listSaved();
      return Right([for (final item in page.items) item.toSavedEvent()]);
    } on Object catch (error) {
      return Left(await _failure(error, 'listSaved'));
    }
  }

  @override
  FutureEither<Unit> setSaved(String eventId, {required bool saved}) async {
    try {
      await (saved ? _remote.save(eventId) : _remote.unsave(eventId));
      return const Right(unit);
    } on Object catch (error) {
      return Left(await _failure(error, 'setSaved'));
    }
  }

  Future<Failure> _failure(Object error, String method) async {
    if (error is Exception) {
      return error.toFailure(source: '$runtimeType.$method');
    }
    // A response that does not match the contract.
    return InvalidResponseFailure(source: '$runtimeType.$method');
  }
}
