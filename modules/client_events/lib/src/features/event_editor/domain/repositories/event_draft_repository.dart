import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The Draft of a user on this device (BRQ-04 S1, R12, A18). One Draft per
/// signed-in user id.
abstract interface class EventDraftRepository {
  /// The kept Draft; null when there is none or it cannot be read.
  FutureEither<EventDraft?> read(String ownerId);

  FutureEither<Unit> write(String ownerId, EventDraft draft);

  FutureEither<Unit> clear(String ownerId);
}
