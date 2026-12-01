import 'package:client_events/src/features/event_page/data/datasources/event_page_remote_data_source.dart';
import 'package:client_events/src/features/event_page/data/mappers/event_page_failure_mapper.dart';
import 'package:client_events/src/features/event_page/data/mappers/event_page_mapper.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_page_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventPageRepository)
class EventPageRepositoryImpl implements EventPageRepository {
  EventPageRepositoryImpl(this._remoteDataSource);

  final EventPageRemoteDataSource _remoteDataSource;

  @override
  FutureEither<EventPageDetail> getEvent(String eventId) async {
    try {
      return Right((await _remoteDataSource.getEvent(eventId)).toEntity());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.getEvent');
        return Left(failure.toEventPageFailure());
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.getEvent'));
    }
  }
}
