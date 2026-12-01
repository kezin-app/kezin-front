import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_outcome.dart';
import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart';
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:client_feed/src/common/location/domain/usecases/locate_near_you.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ResolveNearYouParams extends Equatable {
  const ResolveNearYouParams({required this.interactive});

  /// True when the person used "near you": the explanation and the system
  /// dialog may follow. False for a silent check (start, return to the
  /// app): it never asks anything (BRQ-01 AC12).
  final bool interactive;

  @override
  List<Object?> get props => [interactive];
}

/// One use of "near you" (BRQ-03 S6, BRQ-01 S7, A17).
///
/// - allowed: the approximate position is read;
/// - first interactive use: the explanation comes first;
/// - interactive, explained, still askable: the system dialog;
/// - denied: a district is needed; denied permanently: the settings banner;
/// - a silent check changes nothing for an askable permission.
///
/// The position is never stored; a revoked permission reads as denied.
@lazySingleton
class ResolveNearYouUseCase
    extends UseCase<NearYouOutcome, ResolveNearYouParams> {
  ResolveNearYouUseCase(this._location, this._preferences);

  final DeviceLocationRepository _location;
  final NearYouPreferencesRepository _preferences;

  @override
  FutureEither<NearYouOutcome> call(ResolveNearYouParams params) async {
    try {
      var permission = await _location.permission();
      if (permission == DeviceLocationPermission.askable) {
        if (!params.interactive) return const Right(NearYouIdle());
        if (!await _preferences.wasExplained()) {
          return const Right(NearYouNeedsExplanation());
        }
        permission = await _location.request();
      }
      if (!params.interactive &&
          permission == DeviceLocationPermission.serviceOff) {
        return const Right(NearYouIdle());
      }
      return Right(await locateNearYou(_location, permission));
    } on Object {
      return const Right(NearYouNeedsDistrict());
    }
  }
}
