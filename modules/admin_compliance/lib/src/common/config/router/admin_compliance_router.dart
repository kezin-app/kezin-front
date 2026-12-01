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
        path: AdminCompliancePaths.homeSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminActionLogRoute.page,
        path: AdminCompliancePaths.actionLogSegment,
      ),
      AutoRoute(
        page: AdminAccessLogRoute.page,
        path: AdminCompliancePaths.accessLogSegment,
      ),
      AutoRoute(
        page: AdminIncidentsRoute.page,
        path: AdminCompliancePaths.incidentsSegment,
      ),
      AutoRoute(
        page: AdminIncidentRoute.page,
        path: AdminCompliancePaths.incidentSegment,
      ),
      AutoRoute(
        page: AdminAppConfigRoute.page,
        path: AdminCompliancePaths.appConfigSegment,
      ),
      AutoRoute(
        page: AdminServerConfigRoute.page,
        path: AdminCompliancePaths.serverConfigSegment,
      ),
      AutoRoute(
        page: AdminLegalDocumentsRoute.page,
        path: AdminCompliancePaths.legalDocumentsSegment,
      ),
      AutoRoute(
        page: AdminLegalDocumentRoute.page,
        path: '${AdminCompliancePaths.legalDocumentsSegment}/:versionId',
      ),
    ],
  ),
];

/// The paths of the compliance section under `/home`: the start is the
/// section's own segment, the rest are below it.
abstract final class AdminCompliancePaths {
  /// The segments below the section's own, in its router.
  static const homeSegment = '';
  static const actionLogSegment = 'action-log';
  static const accessLogSegment = 'access-log';
  static const legalDocumentsSegment = 'legal-documents';
  static const appConfigSegment = 'app-config';
  static const serverConfigSegment = 'server-config';
  static const incidentsSegment = 'incidents';
  static const incidentSegment = 'incidents/:incidentId';

  static const home = 'compliance';
  static const actionLog = 'compliance/action-log';
  static const accessLog = 'compliance/access-log';
  static const legalDocuments = 'compliance/legal-documents';
  static const appConfig = 'compliance/app-config';
  static const serverConfig = 'compliance/server-config';
  static const incidents = 'compliance/incidents';

  /// The absolute paths of the logs.
  static const actionLogPath = '/home/$actionLog';
  static const accessLogPath = '/home/$accessLog';
  static const legalDocumentsPath = '/home/$legalDocuments';
  static const appConfigPath = '/home/$appConfig';
  static const serverConfigPath = '/home/$serverConfig';

  /// The absolute path of the incident list.
  static const incidentsPath = '/home/$incidents';

  /// The absolute path of one incident.
  static String incidentOf(String incidentId) =>
      '$incidentsPath/${Uri.encodeComponent(incidentId)}';
}

/// Registers what opens an incident in [registry], so a staff alert opens it
/// (ADMIN-MODULES.md §4). [open] opens an absolute path of the admin router;
/// `apps/admin_app` passes its own router's.
void registerAdminComplianceRoutes(
  AdminRouteRegistry registry,
  void Function(String path) open,
) {
  registry.register<AdminIncidentRouteContract>(
    (contract) => open(AdminCompliancePaths.incidentOf(contract.incidentId)),
  );
}
