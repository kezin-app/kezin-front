import 'dart:convert';

import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: RecentSearchesRepository)
class RecentSearchesRepositoryImpl implements RecentSearchesRepository {
  RecentSearchesRepositoryImpl(this._storage);

  /// The recent queries on the device (BRQ-03 R7).
  static const storageKey = 'feed_recent_searches';

  final LocalStorage _storage;

  @override
  FutureEither<List<String>> read() => _guard('read', _read);

  @override
  FutureEither<List<String>> add(String query) => _guard('add', () async {
    final text = query.trim();
    if (text.isEmpty) return _read();
    final kept = [
      text,
      for (final existing in await _read())
        if (existing.toLowerCase() != text.toLowerCase()) existing,
    ].take(RecentSearchesRepository.maxQueries).toList();
    await _write(kept);
    return kept;
  });

  @override
  FutureEither<List<String>> remove(String query) => _guard('remove', () async {
    final kept = [
      for (final existing in await _read())
        if (existing != query) existing,
    ];
    await _write(kept);
    return kept;
  });

  @override
  FutureEither<List<String>> clear() => _guard('clear', () async {
    await _write(const []);
    return const <String>[];
  });

  Future<List<String>> _read() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) return const [];
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      // A history that cannot be decoded reads as empty.
      return const [];
    }
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is String && item.trim().isNotEmpty) item,
    ].take(RecentSearchesRepository.maxQueries).toList();
  }

  Future<void> _write(List<String> queries) async {
    if (queries.isEmpty) {
      await _storage.delete(key: storageKey);
    } else {
      await _storage.write(key: storageKey, value: jsonEncode(queries));
    }
  }

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
