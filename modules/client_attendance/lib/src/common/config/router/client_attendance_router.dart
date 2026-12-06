import 'package:auto_route/auto_route.dart';
import 'package:client_attendance/src/features/check_off/presentation/screens/check_off_screen.dart';
import 'package:client_attendance/src/features/event_qr/presentation/screens/event_qr_screen.dart';
import 'package:client_attendance/src/features/scanner/presentation/screens/scanner_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_attendance_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAttendanceRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientAttendanceRoutes;
}

/// Over the whole app, opened by path (`ClientAttendancePaths`): the
/// Organizer's QR code (Story 108.1), the in-app scanner (Story 108.2) and
/// «Кто был» (Story 108.4).
final List<AutoRoute> clientAttendanceRoutes = [
  AutoRoute(
    page: EventQrRoute.page,
    path: ClientAttendancePaths.eventQr,
  ),
  AutoRoute(
    page: ScannerRoute.page,
    path: ClientAttendancePaths.scanner,
  ),
  AutoRoute(
    page: CheckOffRoute.page,
    path: ClientAttendancePaths.checkOff,
  ),
];
