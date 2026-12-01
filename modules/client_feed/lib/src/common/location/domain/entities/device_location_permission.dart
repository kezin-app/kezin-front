/// What the device allows the app to do about location, reduced to what
/// the flow needs (BRQ-01 S7, A17).
enum DeviceLocationPermission {
  /// Never asked, or denied once and the system still asks again.
  askable,

  /// The app may read the approximate location while in use.
  granted,

  /// Denied permanently (or restricted); only the system settings change it.
  deniedForever,

  /// Allowed, but the location service of the device is off.
  serviceOff,
}
