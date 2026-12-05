import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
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
    // Whatever the device cannot do falls back to choosing a district.
    final explained = await _preferences.markExplained();
    if (explained.isLeft()) return const Right(NearYouNeedsDistrict());
    final requested = await _location.request();
    final permission = requested.fold<DeviceLocationPermission?>(
      (_) => null,
      (permission) => permission,
    );
    if (permission == null) return const Right(NearYouNeedsDistrict());
    return Right(await locateNearYou(_location, permission));
  }
}
