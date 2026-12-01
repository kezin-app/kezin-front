import 'dart:convert';

import 'package:client_events/src/features/event_editor/data/mappers/event_draft_json.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The Draft on the device's [LocalStorage], one key per user id (BRQ-04
/// R12, NFR-08): it survives restarts and session expiry. An unreadable
/// value reads as no Draft.
@Singleton(as: EventDraftRepository)
class LocalEventDraftRepository implements EventDraftRepository {
  LocalEventDraftRepository(this._storage);

  static const keyPrefix = 'event_draft_';

  final LocalStorage _storage;

  static String keyOf(String ownerId) => '$keyPrefix$ownerId';

  @override
  FutureEither<EventDraft?> read(String ownerId) async {
    try {
      final raw = await _storage.read(key: keyOf(ownerId));
      if (raw == null) return const Right(null);
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return const Right(null);
      return Right(EventDraftJson.fromJson(json));
    } on Object {
      return const Right(null);
    }
  }

  @override
  FutureEither<Unit> write(String ownerId, EventDraft draft) async {
    try {
      await _storage.write(
        key: keyOf(ownerId),
        value: jsonEncode(draft.toJson()),
      );
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.write'));
    }
  }

  @override
  FutureEither<Unit> clear(String ownerId) async {
    try {
      await _storage.delete(key: keyOf(ownerId));
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.clear'));
    }
  }
}
