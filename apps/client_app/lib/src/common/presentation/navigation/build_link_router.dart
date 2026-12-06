import 'package:client_app/src/common/presentation/navigation/link_router.dart';
import 'package:shared/shared.dart';

/// The links the client app opens (Story 103.8): `/e/{event_id}` and
/// `/u/{user_id}` (Q-INVITATIONS-2; the profile path is Story 103.8 D1).
/// `/i/{token}` is the private link of Story 106.3.
LinkRouter buildLinkRouter() => LinkRouter(
  patterns: [
    // The event page (Story 103.2): guests and users alike, no sign-in.
    LinkPattern.withId(
      name: 'event',
      prefix: 'e',
      path: ClientEventsPaths.eventPageOf,
    ),
    // A private link (Story 106.3): guests and users alike.
    LinkPattern.withId(
      name: 'private_invite',
      prefix: 'i',
      path: ClientEventsPaths.privateInviteOf,
    ),
    LinkPattern.withId(
      name: 'profile',
      prefix: 'u',
      path: ClientProfilePaths.publicProfileOf,
    ),
  ],
);
