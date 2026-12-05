import 'dart:convert';

import 'package:client_attendance/src/common/data/models/pending_scan_model.dart';
import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:client_attendance/src/common/domain/repositories/pending_scan_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The queue on the device's [LocalStorage], one key per user id. An
/// unreadable value is an empty queue: a scan that cannot be read cannot be
/// sent, and the user can scan again. A storage error is a failure.
@Singleton(as: PendingScanRepository)
class LocalPendingScanRepository implements PendingScanRepository {
  LocalPendingScanRepository(this._storage);

  final LocalStorage _storage;

  static String _key(String userId) => 'attendance.pending_scans.$userId';

  @override
  FutureEither<List<PendingScan>> list(String userId) =>
      _guard('list', () => _read(userId));

  @override
  FutureEither<Unit> add(String userId, PendingScan scan) =>
      _guard('add', () async {
        final scans = await _read(userId);
        await _write(userId, [...scans, scan]);
        return unit;
      });

  @override
  FutureEither<Unit> remove(String userId, String scanId) =>
      _guard('remove', () async {
        final scans = await _read(userId);
        final kept = [
          for (final scan in scans)
            if (scan.id != scanId) scan,
        ];
        if (kept.length != scans.length) await _write(userId, kept);
        return unit;
      });

  FutureEither<T> _guard<T>(
    String operation,
    Future<T> Function() body,
  ) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }

  Future<List<PendingScan>> _read(String userId) async {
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
