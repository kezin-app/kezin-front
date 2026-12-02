import 'dart:convert';

import 'package:client_attendance/src/common/data/models/pending_scan_model.dart';
import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:client_attendance/src/common/domain/repositories/pending_scan_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The queue on the device's [LocalStorage], one key per user id. An
/// unreadable value is an empty queue: a scan that cannot be read cannot be
/// sent, and the user can scan again.
@Singleton(as: PendingScanRepository)
class LocalPendingScanRepository implements PendingScanRepository {
  LocalPendingScanRepository(this._storage);

  final LocalStorage _storage;

  static String _key(String userId) => 'attendance.pending_scans.$userId';

  @override
  Future<List<PendingScan>> list(String userId) async {
    final raw = await _storage.read(key: _key(userId));
    if (raw == null) return const [];
    try {
      final items = jsonDecode(raw) as List<dynamic>;
      return [
        for (final item in items)
          PendingScanModel.fromJson(item as Map<String, dynamic>).toEntity(),
      ];
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> add(String userId, PendingScan scan) async {
    final scans = await list(userId);
    await _write(userId, [...scans, scan]);
  }

  @override
  Future<void> remove(String userId, String scanId) async {
    final scans = await list(userId);
    final kept = [
      for (final scan in scans)
        if (scan.id != scanId) scan,
    ];
    if (kept.length == scans.length) return;
    await _write(userId, kept);
  }

  Future<void> _write(String userId, List<PendingScan> scans) async {
    if (scans.isEmpty) {
      await _storage.delete(key: _key(userId));
      return;
    }
    await _storage.write(
      key: _key(userId),
      value: jsonEncode([
        for (final scan in scans) PendingScanModel.fromEntity(scan).toJson(),
      ]),
    );
  }
}
