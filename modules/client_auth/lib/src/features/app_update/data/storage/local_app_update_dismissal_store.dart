import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the dismissed `latest_version` in the [LocalStorage] of the device
/// (Story 101.8, D3). The version is also held in memory, so a write that
/// fails does not bring the banner back during the same run.
@Singleton(as: AppUpdateDismissalStore)
class LocalAppUpdateDismissalStore implements AppUpdateDismissalStore {
  LocalAppUpdateDismissalStore(this._storage);

  static const key = 'dismissed_app_update_version';

  final LocalStorage _storage;
  String? _dismissed;

  @override
  Future<String?> read() async => _dismissed ?? await _storage.read(key: key);

  @override
  Future<void> write(String latestVersion) {
    _dismissed = latestVersion;
    return _storage.write(key: key, value: latestVersion);
  }
}
