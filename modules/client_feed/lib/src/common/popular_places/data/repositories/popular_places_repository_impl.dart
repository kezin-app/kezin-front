import 'package:client_feed/src/common/popular_places/data/datasources/popular_places_remote_data_source.dart';
import 'package:client_feed/src/common/popular_places/data/mappers/popular_places_mapper.dart';
import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/popular_places/domain/repositories/popular_places_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PopularPlacesRepository)
class PopularPlacesRepositoryImpl implements PopularPlacesRepository {
  PopularPlacesRepositoryImpl(this._remoteDataSource);

  final PopularPlacesRemoteDataSource _remoteDataSource;

  @override
  FutureEither<List<PopularPlace>> list({String? cityId}) async {
    try {
      final response = await _remoteDataSource.listPlaces(
        limit: PopularPlacesRepository.limit,
        cityId: cityId,
      );
      return Right(response.toEntities());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.list'));
      }
      // A response that does not match the contract.
      return Left(InvalidResponseFailure(source: '$runtimeType.list'));
    }
  }
}
