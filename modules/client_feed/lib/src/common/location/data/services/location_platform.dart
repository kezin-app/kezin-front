import 'package:app_settings/app_settings.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

/// The thin edge to the location plugins (Story 103.9); the repository above
/// it is tested with a fake.
abstract interface class LocationPlatform {
  Future<DeviceLocationPermission> permission();

  Future<DeviceLocationPermission> request();

  /// One low-accuracy reading within [timeout].
  Future<({double latitude, double longitude})> read({
    required Duration timeout,
  });

  Future<void> openSettings();
}

/// `geolocator` for the permission and the position (approximate location
/// only: Android declares the coarse permission, iOS reduced accuracy) and
/// `app_settings` for the settings of the app.
@LazySingleton(as: LocationPlatform)
class GeolocatorLocationPlatform implements LocationPlatform {
  const GeolocatorLocationPlatform();

  @override
  Future<DeviceLocationPermission> permission() async =>
      _mapChecked(await Geolocator.checkPermission());

  @override
  Future<DeviceLocationPermission> request() async =>
      _mapChecked(await Geolocator.requestPermission());

  @override
  Future<({double latitude, double longitude})> read({
    required Duration timeout,
  }) async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: timeout,
      ),
    );
    return (latitude: position.latitude, longitude: position.longitude);
  }

  @override
  Future<void> openSettings() => AppSettings.openAppSettings();

  Future<DeviceLocationPermission> _mapChecked(
    LocationPermission permission,
  ) async {
    final mapped = _map(permission);
    if (mapped == DeviceLocationPermission.granted &&
        !await Geolocator.isLocationServiceEnabled()) {
      return DeviceLocationPermission.serviceOff;
    }
    return mapped;
  }

  DeviceLocationPermission _map(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.always ||
        LocationPermission.whileInUse => DeviceLocationPermission.granted,
        LocationPermission.deniedForever =>
          DeviceLocationPermission.deniedForever,
        LocationPermission.denied || LocationPermission.unableToDetermine =>
          DeviceLocationPermission.askable,
      };
}
