import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Keeps the chosen district on the device (BRQ-03 S6 step 2).
@lazySingleton
class SaveNearYouDistrictUseCase extends UseCase<Unit, String> {
  SaveNearYouDistrictUseCase(this._preferences);

  final NearYouPreferencesRepository _preferences;

  @override
  FutureEither<Unit> call(String params) => _preferences.saveDistrictId(params);
}
