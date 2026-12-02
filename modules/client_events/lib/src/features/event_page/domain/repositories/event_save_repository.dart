import 'package:core/core.dart';

/// Saves and unsaves an event of the signed-in viewer (`events_save_event`,
/// `events_unsave_event`; both idempotent).
abstract interface class EventSaveRepository {
  FutureEither<bool> setSaved(String eventId, {required bool saved});
}
