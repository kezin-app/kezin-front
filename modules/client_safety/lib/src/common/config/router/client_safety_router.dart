import 'package:auto_route/auto_route.dart';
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

/// Over the whole app, opened by path (`ClientSafetyPaths`; Epic 111:
/// reports, blocks, appeals).
final List<AutoRoute> clientSafetyRoutes = [
  AutoRoute(
    page: GuestComplaintRoute.page,
    path: ClientSafetyPaths.guestComplaint,
  ),
  AutoRoute(
    page: ReportCaseRoute.page,
    path: ClientSafetyPaths.reportCase,
  ),
  AutoRoute(
    page: ModerationDecisionRoute.page,
    path: ClientSafetyPaths.decision,
  ),
  AutoRoute(
    page: AutomatedDecisionRoute.page,
    path: ClientSafetyPaths.automatedDecision,
  ),
  AutoRoute(
    page: AppealFormRoute.page,
    path: ClientSafetyPaths.appeal,
  ),
  AutoRoute(
    page: BlockConfirmationRoute.page,
    path: ClientSafetyPaths.block,
  ),
  AutoRoute(
    page: BlockedUsersRoute.page,
    path: ClientSafetyPaths.blockedUsers,
  ),
  AutoRoute(
    page: ReportFormRoute.page,
    path: ClientSafetyPaths.reportForm,
  ),
];
