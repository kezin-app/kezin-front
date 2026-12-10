import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// [NearYouPreferencesRepository] on the [LocalStorage] of the device. An
/// empty value reads as none.
@LazySingleton(as: NearYouPreferencesRepository)
class NearYouPreferencesRepositoryImpl implements NearYouPreferencesRepository {
  const NearYouPreferencesRepositoryImpl(this._storage);

  static const explainedKey = 'near_you_explained';
  static const districtKey = 'near_you_district_id';
  static const districtNameKey = 'near_you_district_name';

  final LocalStorage _storage;

  @override
  FutureEither<bool> wasExplained() => _guard(
    'wasExplained',
    () async => await _storage.read(key: explainedKey) == 'true',
  );

  @override
  FutureEither<Unit> markExplained() => _guard('markExplained', () async {
    await _storage.write(key: explainedKey, value: 'true');
    return unit;
  });

  @override
  FutureEither<NearYouDistrict?> readDistrict() =>
      _guard('readDistrict', () async {
        final id = await _storage.read(key: districtKey);
        if (id == null || id.isEmpty) return null;
        final name = await _storage.read(key: districtNameKey);
        return NearYouDistrict(id: id, name: name ?? '');
      });

  @override
  FutureEither<Unit> saveDistrict(NearYouDistrict district) =>
      _guard('saveDistrict', () async {
        await _storage.write(key: districtKey, value: district.id);
        await _storage.write(key: districtNameKey, value: district.name);
        return unit;
      });

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
