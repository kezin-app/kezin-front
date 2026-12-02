import 'package:client_events/src/features/event_organizer/domain/entities/release_result.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/roster_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/waitlist_entry.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The organizer's roster, release and waitlist (`participations_list_roster`,
/// `participations_release_unconfirmed`, `participations_list_waitlist`,
/// `participations_promote_waitlist_entry`).
abstract interface class EventRosterRepository {
  FutureEither<List<RosterEntry>> roster(String eventId);

  FutureEither<ReleaseResult> releaseUnconfirmed(String eventId);

  FutureEither<List<WaitlistEntry>> waitlist(String eventId);

  /// Promotes [entryId] out of order into a free seat (BRQ-05 R2, R5).
  FutureEither<Unit> promote(String eventId, String entryId);
}
