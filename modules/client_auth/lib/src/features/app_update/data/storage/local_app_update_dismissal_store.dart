import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the dismissed `latest_version` in the [LocalStorage] of the device
/// (Story 101.8, D3).
@Singleton(as: AppUpdateDismissalStore)
class LocalAppUpdateDismissalStore implements AppUpdateDismissalStore {
  LocalAppUpdateDismissalStore(this._storage);

  static const key = 'dismissed_app_update_version';

  final LocalStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String latestVersion) =>
      _storage.write(key: key, value: latestVersion);
}
