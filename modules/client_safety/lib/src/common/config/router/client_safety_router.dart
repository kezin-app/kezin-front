import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/config/constants/client_safety_navigation_paths.dart';
import 'package:client_safety/src/features/blocks/presentation/screens/block_confirmation_screen.dart';
import 'package:client_safety/src/features/blocks/presentation/screens/blocked_users_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/appeal_form_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/automated_decision_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/guest_complaint_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/moderation_decision_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/report_case_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/report_form_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_safety_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientSafetyRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [...clientSafetyRoutes];
}

/// Over the whole app, pushed by the openers of the route contracts of
/// Epic 111 (reports, blocks, appeals).
final List<AutoRoute> clientSafetyRoutes = [
  AutoRoute(
    page: GuestComplaintRoute.page,
    path: ClientSafetyNavigationPaths.guestComplaint,
  ),
  AutoRoute(
    page: ReportCaseRoute.page,
    path: ClientSafetyNavigationPaths.reportCase,
  ),
  AutoRoute(
    page: ModerationDecisionRoute.page,
    path: ClientSafetyNavigationPaths.decision,
  ),
  AutoRoute(
    page: AutomatedDecisionRoute.page,
    path: ClientSafetyNavigationPaths.automatedDecision,
  ),
  AutoRoute(
    page: AppealFormRoute.page,
    path: ClientSafetyNavigationPaths.appeal,
  ),
  AutoRoute(
    page: BlockConfirmationRoute.page,
    path: ClientSafetyNavigationPaths.block,
  ),
  AutoRoute(
    page: BlockedUsersRoute.page,
    path: ClientSafetyNavigationPaths.blockedUsers,
  ),
  AutoRoute(
    page: ReportFormRoute.page,
    path: ClientSafetyNavigationPaths.reportForm,
  ),
];
