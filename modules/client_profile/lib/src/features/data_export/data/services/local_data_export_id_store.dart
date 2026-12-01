import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Keeps the export id of this device in the [LocalStorage].
@Singleton(as: DataExportIdStore)
class LocalDataExportIdStore implements DataExportIdStore {
  LocalDataExportIdStore(this._storage);

  static const key = 'data_export_id';

  final LocalStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String exportId) =>
      _storage.write(key: key, value: exportId);

  @override
  Future<void> clear() => _storage.delete(key: key);
}
