import 'package:admin_places/src/features/place_form/presentation/screens/admin_place_form_screen.dart';
import 'package:admin_places/src/features/places/presentation/screens/admin_places_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_places_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminPlacesRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminPlacesRoutes;
}

/// The host of the places section: an empty page with the section's own
/// router, so the section keeps its own stack of screens (the list, a place
/// opened from it, …) while the user is in another section.
const adminPlacesShellRoute = EmptyShellRoute('AdminPlacesShellRoute');

/// The places section, under the path segment of `AdminSection.places`: the
/// section's host route with its screens below it. `apps/admin_app` lists it
/// among the shell's children and as one of the shell's tabs
/// (`AdminAppRouter.sectionTabs`) before the `:section` catch-all; the
/// shell's role gate covers it.
final List<AutoRoute> adminPlacesRoutes = [
  AutoRoute(
    page: adminPlacesShellRoute.page,
    path: AdminSection.places.segment,
    children: [
      AutoRoute(
        page: AdminPlacesRoute.page,
        path: AdminPlacesPaths.listSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminPlaceFormRoute.page,
        path: AdminPlacesPaths.formSegment,
      ),
    ],
  ),
];

/// The paths of the places section under `/home`: the list is the section's
/// own segment.
abstract final class AdminPlacesPaths {
  /// The segments below the section's own, in its router.
  static const listSegment = '';

  /// A place by its id, or `new` for a place that does not exist yet.
  static const formSegment = ':placeId';
  static const newSegment = 'new';

  static const list = 'places';

  /// The absolute path of the place list.
  static const listPath = '/home/$list';

  /// The absolute path of the form that adds a place.
  static const newPlacePath = '/home/$list/new';

  /// The absolute path of the form of a place.
  static String placeOf(String placeId) =>
      '/home/$list/${Uri.encodeComponent(placeId)}';
}
