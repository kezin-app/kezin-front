import 'dart:convert';

import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: FeedFiltersRepository)
class FeedFiltersRepositoryImpl implements FeedFiltersRepository {
  FeedFiltersRepositoryImpl(this._storage);

  /// The filters on the device (BRQ-03 R7).
  static const storageKey = 'feed_filters';

  final LocalStorage _storage;

  @override
  FutureEither<FeedFilters> read() async {
    final String? raw;
    try {
      raw = await _storage.read(key: storageKey);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.read'));
    }
    if (raw == null) return const Right(FeedFilters.empty);
    try {
      final json = jsonDecode(raw);
      return Right(
        json is Map<String, Object?> ? _decode(json) : FeedFilters.empty,
      );
    } on Object {
      // A value that cannot be decoded reads as no filters.
      return const Right(FeedFilters.empty);
    }
  }

  @override
  FutureEither<Unit> write(FeedFilters filters) async {
    try {
      if (filters.isEmpty) {
        await _storage.delete(key: storageKey);
      } else {
        await _storage.write(
          key: storageKey,
          value: jsonEncode(_encode(filters)),
        );
      }
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.write'));
    }
  }

  Map<String, Object?> _encode(FeedFilters filters) => {
    'city': filters.cityId,
    'categories': filters.categoryIds,
    'date': filters.date?.name,
    'from': _format(filters.customSpan?.from),
    'to': _format(filters.customSpan?.to),
    'languages': filters.languages,
    'free_seats': filters.hasFreeSeats,
  };

  String? _format(DateTime? date) =>
      date == null ? null : FeedFilters.formatDate(date);

  FeedFilters _decode(Map<String, Object?> json) {
    final preset = FeedDatePreset.values
        .where((value) => value.name == json['date'])
        .firstOrNull;
    final from = _parseDate(json['from']);
    final to = _parseDate(json['to']);
    final span = from == null || to == null
        ? null
        : FeedDateSpan(from: from, to: to);
    return FeedFilters(
      cityId: switch (json['city']) {
        final String city => city,
        _ => null,
      },
      categoryIds: _strings(json['categories']),
      // Own dates need their range; without it the date is not filtered.
      date: preset == FeedDatePreset.custom && span == null ? null : preset,
      customSpan: preset == FeedDatePreset.custom ? span : null,
      languages: [
        for (final code in _strings(json['languages']))
          if (FeedFilters.languageCodes.contains(code)) code,
      ],
      hasFreeSeats: json['free_seats'] == true,
    );
  }

  List<String> _strings(Object? value) => value is List
      ? [
          for (final item in value)
            if (item is String) item,
        ]
      : const [];

  DateTime? _parseDate(Object? value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? null
        : DateTime.utc(parsed.year, parsed.month, parsed.day);
  }
}
