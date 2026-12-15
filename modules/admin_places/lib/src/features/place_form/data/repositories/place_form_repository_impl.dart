import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_form_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_reference_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/mappers/place_form_mapper.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PlaceFormRepository)
class PlaceFormRepositoryImpl implements PlaceFormRepository {
  PlaceFormRepositoryImpl(this._remote, this._reference);

  final PlaceFormRemoteDataSource _remote;
  final PlaceReferenceRemoteDataSource _reference;

  /// Reading one place takes nothing but its id, so a `422` means the id in
  /// the address is malformed: no such place exists.
  static Failure _missingWhenMalformed(Failure failure) {
    if (failure is! AdminApiFailure || failure.statusCode != 422) {
      return failure;
    }
    return AdminApiFailure(
      source: failure.source,
      statusCode: 404,
      errorCode: 'PLACE_NOT_FOUND',
      details: const FailureDetails(statusCode: 404),
    );
  }

  @override
  FutureEither<PlaceDetails> get(String placeId) async {
    final source = '$runtimeType.get';
    try {
      return Right((await _remote.get(placeId)).toEntity());
    } on Object catch (error) {
      return Left(
        _missingWhenMalformed(error.toAdminApiFailure(source: source)),
      );
    }
  }

  @override
  FutureEither<PlaceDetails> create(PlaceDraft draft) async {
    final source = '$runtimeType.create';
    try {
      return Right((await _remote.create(draft.toApi())).toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<PlaceDetails> update(
    PlaceRevision revision,
    PlaceDraft draft,
  ) async {
    final source = '$runtimeType.update';
    try {
      final response = await _remote.update(
        revision.placeId,
        draft.toUpdateApi(revision.updatedAt),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<PlaceCatalog> catalog() async {
    final source = '$runtimeType.catalog';
    try {
      final cities = await _reference.cities();
      final districts = cities.isEmpty
          ? <CatalogItem>[]
          : await _reference.districts(cities.first.id);
      final categories = await _reference.categories();
      return Right(
        PlaceCatalog(
          cities: [for (final item in cities) item.toEntity()],
          districts: [for (final item in districts) item.toEntity()],
          categories: [for (final item in categories) item.toEntity()],
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<List<PlaceLocation>> searchLocations(String query) async {
    final source = '$runtimeType.searchLocations';
    try {
      final matches = await _reference.searchLocations(query);
      return Right([
        for (final match in matches)
          PlaceLocation(
            name: match.name,
            address: match.address,
            latitude: match.latitude,
            longitude: match.longitude,
          ),
      ]);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
