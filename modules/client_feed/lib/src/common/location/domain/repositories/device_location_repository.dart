import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The location of the device (Story 103.9). Nothing here stores a position.
abstract interface class DeviceLocationRepository {
  /// The current permission; never shows a system dialog.
  FutureEither<DeviceLocationPermission> permission();

  /// Shows the system dialog for approximate location, when in use only,
  /// and returns the permission afterwards.
  FutureEither<DeviceLocationPermission> request();

  /// One reading of the approximate position (rounded); a failure when it
  /// cannot be read in time.
  FutureEither<ApproximateLocation> current();

  /// Opens the settings of the app on the device.
  FutureEither<Unit> openSettings();
}
