import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// [NearYouPreferencesRepository] on the [LocalStorage] of the device. An
/// empty value reads as none.
@LazySingleton(as: NearYouPreferencesRepository)
class NearYouPreferencesRepositoryImpl implements NearYouPreferencesRepository {
  const NearYouPreferencesRepositoryImpl(this._storage);

  static const explainedKey = 'near_you_explained';
  static const districtKey = 'near_you_district_id';

  final LocalStorage _storage;

  @override
  Future<bool> wasExplained() async =>
      await _storage.read(key: explainedKey) == 'true';

  @override
  Future<void> markExplained() =>
      _storage.write(key: explainedKey, value: 'true');

  @override
  Future<String?> readDistrictId() async {
    final value = await _storage.read(key: districtKey);
    return value == null || value.isEmpty ? null : value;
  }

  @override
  Future<void> saveDistrictId(String districtId) =>
      _storage.write(key: districtKey, value: districtId);
}
