/// The `latest_version` whose update banner the user dismissed (BRQ-01
/// A23), kept on the device.
abstract interface class AppUpdateDismissalStore {
  Future<String?> read();

  Future<void> write(String latestVersion);
}
