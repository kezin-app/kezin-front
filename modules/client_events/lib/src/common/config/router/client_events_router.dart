import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/constants/client_events_navigation_paths.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_address_search_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_cancel_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_editor_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_place_detail_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_place_picker_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/place_page_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/popular_places_screen.dart';
import 'package:client_events/src/features/event_organizer/presentation/screens/event_organizer_screen.dart';
import 'package:client_events/src/features/event_page/presentation/screens/event_page_screen.dart';
import 'package:client_events/src/features/sharing/presentation/screens/invite_users_screen.dart';
import 'package:client_events/src/features/sharing/presentation/screens/private_invite_screen.dart';
import 'package:client_events/src/features/sharing/presentation/screens/private_link_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

part 'client_events_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientEventsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientEventsPublicRoutes,
    ...clientEventsOrganizerRoutes,
    ...clientEventsSharingRoutes,
  ];
}

/// Over the whole app, opened by path (`ClientEventsPaths`; Story 103.2, D5):
/// a guest and a user open the same page.
final List<AutoRoute> clientEventsPublicRoutes = [
  AutoRoute(
    page: EventPageRoute.page,
    path: ClientEventsPaths.eventPage,
  ),
];

/// Over the whole app (Story 105.1, D2): the event form of a signed-in user
/// is opened by path, the organizer's pages by the module itself.
final List<AutoRoute> clientEventsOrganizerRoutes = [
  AutoRoute(
    page: EventEditorRoute.page,
    path: ClientEventsPaths.eventEditor,
  ),
  AutoRoute(
    page: EventOrganizerRoute.page,
    path: ClientEventsNavigationPaths.eventOrganizer,
  ),
  CustomRoute<bool>(
    page: EventCancelRoute.page,
    path: ClientEventsNavigationPaths.eventCancel,
    customRouteBuilder: <T>(context, child, page) => DialogRoute<T>(
      context: context,
      settings: page,
      builder: (_) => child,
    ),
  ),
  AutoRoute(
    page: EventPlacePickerRoute.page,
    path: ClientEventsNavigationPaths.eventPlacePicker,
  ),
  AutoRoute(
    page: EventPlaceDetailRoute.page,
    path: ClientEventsNavigationPaths.eventPlaceDetail,
  ),
  AutoRoute(
    page: EventAddressSearchRoute.page,
    path: ClientEventsNavigationPaths.eventAddressSearch,
  ),
  AutoRoute(
    page: PopularPlacesRoute.page,
    path: ClientEventsPaths.popularPlaces,
  ),
  AutoRoute(
    page: PlacePageRoute.page,
    path: ClientEventsPaths.placePage,
  ),
];

/// Over the whole app, opened by path (Story 106.1, 106.3, 106.4): the private
/// link of an Organizer's event, "Invite" and a private link page.
final List<AutoRoute> clientEventsSharingRoutes = [
  AutoRoute(
    page: PrivateLinkRoute.page,
    path: ClientEventsPaths.privateLink,
  ),
  AutoRoute(
    page: InviteUsersRoute.page,
    path: ClientEventsPaths.inviteUsers,
  ),
  AutoRoute(
    page: PrivateInviteRoute.page,
    path: ClientEventsPaths.privateInvite,
  ),
];
