import 'dart:convert';

import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: RecentSearchesRepository)
class RecentSearchesRepositoryImpl implements RecentSearchesRepository {
  RecentSearchesRepositoryImpl(this._storage);

  /// The recent queries on the device (BRQ-03 R7).
  static const storageKey = 'feed_recent_searches';

  final LocalStorage _storage;

  @override
  Future<List<String>> read() async {
    try {
      final raw = await _storage.read(key: storageKey);
      if (raw == null) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is String && item.trim().isNotEmpty) item,
      ].take(RecentSearchesRepository.maxQueries).toList();
    } on Object {
      // Unreadable history reads as empty.
      return const [];
    }
  }

  @override
  Future<List<String>> add(String query) async {
    final text = query.trim();
    if (text.isEmpty) return read();
    final kept = [
      text,
      for (final existing in await read())
        if (existing.toLowerCase() != text.toLowerCase()) existing,
    ].take(RecentSearchesRepository.maxQueries).toList();
    await _write(kept);
    return kept;
  }

  @override
  Future<List<String>> remove(String query) async {
    final kept = [
      for (final existing in await read())
        if (existing != query) existing,
    ];
    await _write(kept);
    return kept;
  }

  @override
  Future<List<String>> clear() async {
    await _write(const []);
    return const [];
  }

  Future<void> _write(List<String> queries) async {
    try {
      if (queries.isEmpty) {
        await _storage.delete(key: storageKey);
      } else {
        await _storage.write(key: storageKey, value: jsonEncode(queries));
      }
    } on Object {
      // The history is best effort: a search never fails for it.
    }
  }
}
