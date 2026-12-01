import 'package:client_feed/src/common/location/data/api/kezin_catalog_districts_api.dart';
import 'package:client_feed/src/common/location/data/datasources/districts_remote_data_source.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/repositories/districts_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: DistrictsRepository)
class DistrictsRepositoryImpl implements DistrictsRepository {
  DistrictsRepositoryImpl(this._remote);

  final DistrictsRemoteDataSource _remote;

  @override
  FutureEither<List<NearYouDistrict>> list({
    required String cityId,
    required String languageCode,
  }) async {
    try {
      final page = await _remote.list(
        cityId: cityId,
        languageCode: languageCode,
      );
      return Right([
        for (final item in page.items) item.toEntity(),
      ]);
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.list'));
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.list'));
    }
  }
}

extension on CatalogDistrict {
  NearYouDistrict toEntity() => NearYouDistrict(id: this.id, name: name);
}
