import 'package:admin_compliance/src/common/config/constants/admin_compliance_navigation_paths.dart';
import 'package:admin_compliance/src/features/access_log/presentation/screens/admin_access_log_screen.dart';
import 'package:admin_compliance/src/features/action_log/presentation/screens/admin_action_log_screen.dart';
import 'package:admin_compliance/src/features/app_config/presentation/screens/admin_app_config_screen.dart';
import 'package:admin_compliance/src/features/home/presentation/screens/admin_compliance_home_screen.dart';
import 'package:admin_compliance/src/features/incidents/presentation/screens/admin_incident_screen.dart';
import 'package:admin_compliance/src/features/incidents/presentation/screens/admin_incidents_screen.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/screens/admin_legal_document_screen.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/screens/admin_legal_documents_screen.dart';
import 'package:admin_compliance/src/features/server_config/presentation/screens/admin_server_config_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_compliance_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminComplianceRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminComplianceRoutes;
}

/// The host of the compliance section: an empty page with the section's own
/// router, so the section keeps its own stack of screens (the start, a log
/// opened from it, …) while the user is in another section.
const adminComplianceShellRoute = EmptyShellRoute('AdminComplianceShellRoute');

/// The compliance section, under the path segment of
/// `AdminSection.compliance`: the section's host route with its screens
/// below it. `apps/admin_app` lists it among the shell's children and as one
/// of the shell's tabs (`AdminAppRouter.sectionTabs`) before the `:section`
/// catch-all; the shell's role gate covers it.
final List<AutoRoute> adminComplianceRoutes = [
  AutoRoute(
    page: adminComplianceShellRoute.page,
    path: AdminSection.compliance.segment,
    children: [
      AutoRoute(
        page: AdminComplianceHomeRoute.page,
        path: AdminComplianceNavigationPaths.homeSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminActionLogRoute.page,
        path: AdminComplianceNavigationPaths.actionLogSegment,
      ),
      AutoRoute(
        page: AdminAccessLogRoute.page,
        path: AdminComplianceNavigationPaths.accessLogSegment,
      ),
      AutoRoute(
        page: AdminIncidentsRoute.page,
        path: AdminComplianceNavigationPaths.incidentsSegment,
      ),
      AutoRoute(
        page: AdminIncidentRoute.page,
        path: AdminCompliancePaths.incidentSegment,
      ),
      AutoRoute(
        page: AdminAppConfigRoute.page,
        path: AdminComplianceNavigationPaths.appConfigSegment,
      ),
      AutoRoute(
        page: AdminServerConfigRoute.page,
        path: AdminComplianceNavigationPaths.serverConfigSegment,
      ),
      AutoRoute(
        page: AdminLegalDocumentsRoute.page,
        path: AdminComplianceNavigationPaths.legalDocumentsSegment,
      ),
      AutoRoute(
        page: AdminLegalDocumentRoute.page,
        path: AdminComplianceNavigationPaths.legalDocumentSegment,
      ),
    ],
  ),
];
