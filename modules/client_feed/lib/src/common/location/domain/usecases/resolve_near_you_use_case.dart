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
    // Whatever the device cannot do falls back to choosing a district.
    const fallback = Right<Failure, NearYouOutcome>(NearYouNeedsDistrict());
    var permission = _valueOf(await _location.permission());
    if (permission == null) return fallback;
    if (permission == DeviceLocationPermission.askable) {
      if (!params.interactive) return const Right(NearYouIdle());
      final explained = _valueOf(await _preferences.wasExplained());
      if (explained == null) return fallback;
      if (!explained) return const Right(NearYouNeedsExplanation());
      permission = _valueOf(await _location.request());
      if (permission == null) return fallback;
    }
    if (!params.interactive &&
        permission == DeviceLocationPermission.serviceOff) {
      return const Right(NearYouIdle());
    }
    return Right(await locateNearYou(_location, permission));
  }

  static T? _valueOf<T>(Either<Failure, T> result) =>
      result.fold((_) => null, (value) => value);
}
