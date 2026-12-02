import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/constants/client_events_navigation_paths.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_cancel_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_editor_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_place_detail_screen.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_place_picker_screen.dart';
import 'package:client_events/src/features/event_organizer/presentation/screens/event_organizer_screen.dart';
import 'package:client_events/src/features/event_page/presentation/screens/event_page_screen.dart';
import 'package:client_events/src/features/sharing/presentation/screens/invite_users_screen.dart';
import 'package:client_events/src/features/sharing/presentation/screens/private_invite_screen.dart';
import 'package:client_events/src/features/sharing/presentation/screens/private_link_screen.dart';
import 'package:material_ui/material_ui.dart';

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

/// Over the whole app, pushed by the `EventRouteContract` opener of the
/// client app (Story 103.2, D5): a guest and a user open the same page.
final List<AutoRoute> clientEventsPublicRoutes = [
  AutoRoute(
    page: EventPageRoute.page,
    path: ClientEventsNavigationPaths.eventPage,
  ),
];

/// Over the whole app, pushed by the `CreateEventRouteContract` opener of the
/// client app (Story 105.1, D2): the event form of a signed-in user.
final List<AutoRoute> clientEventsOrganizerRoutes = [
  AutoRoute(
    page: EventEditorRoute.page,
    path: ClientEventsNavigationPaths.eventEditor,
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
];

/// Over the whole app, pushed by the `PrivateLinkRouteContract` opener of the
/// client app (Story 106.1): the private link of an Organizer's event.
final List<AutoRoute> clientEventsSharingRoutes = [
  AutoRoute(
    page: PrivateLinkRoute.page,
    path: ClientEventsNavigationPaths.privateLink,
  ),
  AutoRoute(
    page: InviteUsersRoute.page,
    path: ClientEventsNavigationPaths.inviteUsers,
  ),
  AutoRoute(
    page: PrivateInviteRoute.page,
    path: ClientEventsNavigationPaths.privateInvite,
  ),
];
