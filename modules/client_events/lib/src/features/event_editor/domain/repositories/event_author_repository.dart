import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:core/core.dart';

/// The public profile values of the Organizer row of the editor
/// (`users_get_public_profile`): the row shows the signed-in user as the
/// event page will.
abstract interface class EventAuthorRepository {
  FutureEither<EventOrganizerInfo> read(String userId);
}
