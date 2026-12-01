import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_places/src/common/data/mappers/place_enum_mapper.dart';
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/domain/entities/place_rules.dart';
import 'package:admin_places/src/features/places/data/datasources/place_remote_data_source.dart';
import 'package:admin_places/src/features/places/data/mappers/place_mapper.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/repositories/place_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PlaceRepository)
class PlaceRepositoryImpl implements PlaceRepository {
  PlaceRepositoryImpl(this._remoteDataSource);

  final PlaceRemoteDataSource _remoteDataSource;

  @override
  FutureEither<PlacePage> list(PlaceListQuery query) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: query.page,
        limit: PlaceRules.pageSize,
        sortKey: query.sortKey.value,
        sortingMethod: query.ascending
            ? api.AdminUsersListAccountDeletionsSortingMethod.asc
            : api.AdminUsersListAccountDeletionsSortingMethod.desc,
        state: query.state?.toApi(),
        notChecked90Days: query.notChecked90DaysOnly ? true : null,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Unit> changeState(PlaceStateChange change) async {
    final source = '$runtimeType.changeState';
    try {
      final body = api.AdminPlaceReasonRequest(reason: change.reason);
      if (change.target == PlaceState.archived) {
        await _remoteDataSource.archive(placeId: change.placeId, body: body);
      } else {
        await _remoteDataSource.restore(placeId: change.placeId, body: body);
      }
      return const Right(unit);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
