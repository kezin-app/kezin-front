import 'package:client_app/src/common/presentation/navigation/link_router.dart';
import 'package:shared/shared.dart';

/// The links the client app opens (Story 103.8): `/e/{event_id}` and
/// `/u/{user_id}` (Q-INVITATIONS-2; the profile path is Story 103.8 D1).
/// Story 106.3 registers `/i/{token}` here.
LinkRouter buildLinkRouter() => LinkRouter(
  patterns: [
    // The event page (Story 103.2): guests and users alike, no sign-in.
    LinkPattern.withId(
      name: 'event',
      prefix: 'e',
      contract: EventRouteContract.new,
    ),
    LinkPattern.withId(
      name: 'profile',
      prefix: 'u',
      contract: ProfileRouteContract.new,
    ),
  ],
);
