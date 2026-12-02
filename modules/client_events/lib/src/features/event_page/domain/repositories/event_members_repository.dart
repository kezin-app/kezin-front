import 'package:client_events/src/features/event_page/domain/entities/event_member.dart';
import 'package:core/core.dart';

/// The members list of an event (`participations_list_members`).
abstract interface class EventMembersRepository {
  FutureEither<EventMemberPage> list(String eventId, {required int page});
}
