import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Keeps the chosen district on the device (BRQ-03 S6 step 2).
@lazySingleton
class SaveNearYouDistrictUseCase extends UseCase<Unit, NearYouDistrict> {
  SaveNearYouDistrictUseCase(this._preferences);

  final NearYouPreferencesRepository _preferences;

  @override
  FutureEither<Unit> call(NearYouDistrict params) =>
      _preferences.saveDistrict(params);
}
