import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The saved events of the user (`events_list_saved_events`,
/// `events_save_event`, `events_unsave_event`; Q-SAVE).
abstract interface class SavedEventsRepository {
  /// The saved events, newest saved first.
  FutureEither<List<SavedEvent>> listSaved();

  /// Saves ([saved] true) or unsaves the event [eventId]; both are
  /// idempotent on the server.
  FutureEither<Unit> setSaved(String eventId, {required bool saved});
}
