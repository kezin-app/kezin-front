import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Open settings" of the banner shown when location is denied permanently
/// (BRQ-01 A17).
@lazySingleton
class OpenLocationSettingsUseCase extends UseCase<Unit, NoParams> {
  OpenLocationSettingsUseCase(this._location);

  final DeviceLocationRepository _location;

  @override
  FutureEither<Unit> call(NoParams params) async {
    try {
      await _location.openSettings();
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
