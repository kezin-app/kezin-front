import 'package:auto_route/auto_route.dart';
import 'package:client_attendance/src/common/config/constants/client_attendance_navigation_paths.dart';
import 'package:client_attendance/src/features/event_qr/presentation/screens/event_qr_screen.dart';
import 'package:flutter/widgets.dart';

part 'client_attendance_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAttendanceRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientAttendanceRoutes;
}

/// Over the whole app, pushed by the `EventQrRouteContract` opener of the
/// client app (Story 108.1): the Organizer's QR code.
final List<AutoRoute> clientAttendanceRoutes = [
  AutoRoute(
    page: EventQrRoute.page,
    path: ClientAttendanceNavigationPaths.eventQr,
  ),
];
