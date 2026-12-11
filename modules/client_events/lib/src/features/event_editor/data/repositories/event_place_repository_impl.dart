import 'package:client_events/src/features/event_editor/data/datasources/event_place_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/mappers/place_event_mapper.dart';
import 'package:client_events/src/features/event_editor/data/mappers/place_mapper.dart';
import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_events_page.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventPlaceRepository)
class EventPlaceRepositoryImpl implements EventPlaceRepository {
  EventPlaceRepositoryImpl(this._remote);

  final EventPlaceRemoteDataSource _remote;

  static const _eventsPageSize = 20;

  static String? _utc(DateTime? time) => time?.toUtc().toIso8601String();

  Future<Either<Failure, T>> _guard<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }

  @override
  FutureEither<List<PlaceSummary>> listPlaces({
    String? query,
    String? categoryId,
    DateTime? startAt,
    DateTime? endAt,
  }) => _guard(
    'listPlaces',
    () async => (await _remote.listPlaces(
      query: query,
      categoryId: categoryId,
      startAt: _utc(startAt),
      endAt: _utc(endAt),
    )).items.map((card) => card.toEntity()).toList(),
  );

  @override
  FutureEither<PlaceDetails> getPlace(
    String placeId, {
    DateTime? startAt,
    DateTime? endAt,
  }) => _guard(
    'getPlace',
    () async => (await _remote.getPlace(
      placeId,
      startAt: _utc(startAt),
      endAt: _utc(endAt),
    )).toEntity(),
  );

  @override
  FutureEither<PlaceEventsPage> listPlaceEvents(
    String placeId, {
    required int page,
  }) => _guard(
    'listPlaceEvents',
    () async => (await _remote.listPlaceEvents(
      placeId,
      page: page,
      limit: _eventsPageSize,
    )).toEntity(),
  );

  @override
  FutureEither<List<AddressSuggestion>> searchAddresses(String query) => _guard(
    'searchAddresses',
    () async => (await _remote.searchAddresses(
      query,
    )).items.map((result) => result.toEntity()).toList(),
  );
}
