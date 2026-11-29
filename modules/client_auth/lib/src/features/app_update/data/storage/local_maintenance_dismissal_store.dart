import 'package:client_auth/src/features/app_update/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the dismissed window in the [LocalStorage] of the device, and in
/// memory, so a failed write does not bring the banner back during the run.
@Singleton(as: MaintenanceDismissalStore)
class LocalMaintenanceDismissalStore implements MaintenanceDismissalStore {
  LocalMaintenanceDismissalStore(this._storage);

  static const storageKey = 'dismissed_maintenance_window';

  final LocalStorage _storage;
  String? _dismissed;

  @override
  Future<String?> read() async =>
      _dismissed ?? await _storage.read(key: storageKey);

  @override
  Future<void> write(String key) {
    _dismissed = key;
    return _storage.write(key: storageKey, value: key);
  }
}
