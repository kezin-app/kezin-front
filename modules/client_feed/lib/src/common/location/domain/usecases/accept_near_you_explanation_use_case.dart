import 'package:client_feed/src/common/location/domain/entities/near_you_outcome.dart';
import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart';
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:client_feed/src/common/location/domain/usecases/locate_near_you.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Allow" on the explanation (BRQ-03 S6 step 1): remembers that it was
/// shown, then shows the system dialog and reads the position when allowed.
@lazySingleton
class AcceptNearYouExplanationUseCase
    extends UseCase<NearYouOutcome, NoParams> {
  AcceptNearYouExplanationUseCase(this._location, this._preferences);

  final DeviceLocationRepository _location;
  final NearYouPreferencesRepository _preferences;

  @override
  FutureEither<NearYouOutcome> call(NoParams params) async {
    try {
      await _preferences.markExplained();
      final permission = await _location.request();
      return Right(await locateNearYou(_location, permission));
    } on Object {
      return const Right(NearYouNeedsDistrict());
    }
  }
}
