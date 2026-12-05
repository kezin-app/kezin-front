import 'package:client_feed/src/common/location/data/services/location_platform.dart';
import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: DeviceLocationRepository)
class DeviceLocationRepositoryImpl implements DeviceLocationRepository {
  const DeviceLocationRepositoryImpl(this._platform);

  /// How long a reading may take before it counts as unavailable.
  static const readTimeout = Duration(seconds: 10);

  final LocationPlatform _platform;

  @override
  FutureEither<DeviceLocationPermission> permission() =>
      _guard('permission', _platform.permission);

  @override
  FutureEither<DeviceLocationPermission> request() =>
      _guard('request', _platform.request);

  @override
  FutureEither<ApproximateLocation> current() async {
    try {
      final point = await _platform.read(timeout: readTimeout);
      return Right(
        ApproximateLocation.rounded(
          latitude: point.latitude,
          longitude: point.longitude,
        ),
      );
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.current'));
    }
  }

  @override
  FutureEither<Unit> openSettings() => _guard('openSettings', () async {
    await _platform.openSettings();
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
