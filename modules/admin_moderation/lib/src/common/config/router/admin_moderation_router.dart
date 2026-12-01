import 'package:admin_moderation/src/features/age_reviews/presentation/screens/admin_age_reviews_screen.dart';
import 'package:admin_moderation/src/features/case/presentation/screens/admin_case_group_screen.dart';
import 'package:admin_moderation/src/features/case/presentation/screens/admin_case_screen.dart';
import 'package:admin_moderation/src/features/case/presentation/screens/admin_invitation_file_screen.dart';
import 'package:admin_moderation/src/features/queue/presentation/screens/admin_queue_screen.dart';
import 'package:admin_moderation/src/features/queue/presentation/screens/admin_user_action_screen.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/screens/admin_staff_alerts_screen.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/screens/admin_stop_words_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_moderation_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminModerationRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminModerationRoutes;
}

/// The host of the moderation section: an empty page with the section's own
/// router, so the section keeps its own stack of screens (the queue, a case
/// opened from it, …) while the user is in another section.
const adminModerationShellRoute = EmptyShellRoute('AdminModerationShellRoute');

/// The moderation section, under the path segment of
/// `AdminSection.moderation`: the section's host route with its screens
/// below it. `apps/admin_app` lists it among the shell's children and as one
/// of the shell's tabs (`AdminAppRouter.sectionTabs`) before the `:section`
/// catch-all; the shell's role gate covers it.
final List<AutoRoute> adminModerationRoutes = [
  AutoRoute(
    page: adminModerationShellRoute.page,
    path: AdminSection.moderation.segment,
    children: [
      AutoRoute(
        page: AdminQueueRoute.page,
        path: AdminModerationPaths.queueSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminCaseRoute.page,
        path: '${AdminModerationPaths.casesSegment}/:caseId',
      ),
      AutoRoute(
        page: AdminUserActionRoute.page,
        path: '${AdminModerationPaths.userActionSegment}/:userId',
      ),
      AutoRoute(
        page: AdminCaseGroupRoute.page,
        path: '${AdminModerationPaths.groupsSegment}/:groupId',
      ),
      AutoRoute(
        page: AdminInvitationFileRoute.page,
        path: '${AdminModerationPaths.filesSegment}/:groupId',
      ),
      AutoRoute(
        page: AdminAgeReviewsRoute.page,
        path: AdminModerationPaths.ageReviewsSegment,
      ),
      AutoRoute(
        page: AdminStaffAlertsRoute.page,
        path: AdminModerationPaths.alertsSegment,
      ),
      AutoRoute(
        page: AdminStopWordsRoute.page,
        path: AdminModerationPaths.stopWordsSegment,
      ),
    ],
  ),
];

/// The paths of the moderation section under `/home`: the queue is the
/// section's own segment, the rest are below it.
abstract final class AdminModerationPaths {
  /// The segments below the section's own, in its router.
  static const queueSegment = '';
  static const casesSegment = 'cases';
  static const groupsSegment = 'groups';
  static const filesSegment = 'files';
  static const ageReviewsSegment = 'age-reviews';
  static const alertsSegment = 'alerts';
  static const stopWordsSegment = 'stop-words';
  static const userActionSegment = 'user-action';

  static const queue = 'moderation';
  static const cases = 'moderation/cases';
  static const groups = 'moderation/groups';
  static const files = 'moderation/files';
  static const ageReviews = 'moderation/age-reviews';
  static const alerts = 'moderation/alerts';
  static const stopWords = 'moderation/stop-words';
  static const userAction = 'moderation/user-action';

  /// The absolute path of a case, a group or an invitation file.
  ///
  /// With [applyAction] the case opens the action dialog once it is loaded
  /// (the one-step action from a user's profile).
  static String caseOf(String caseId, {bool applyAction = false}) =>
      '/home/$cases/${Uri.encodeComponent(caseId)}'
      '${applyAction ? '?applyAction=true' : ''}';

  /// The absolute path of the step that opens a case on a user and then the
  /// action dialog.
  static String userActionOf(String userId) =>
      '/home/$userAction/${Uri.encodeComponent(userId)}';
  static String groupOf(String groupId) =>
      '/home/$groups/${Uri.encodeComponent(groupId)}';
  static String fileOf(String groupId) =>
      '/home/$files/${Uri.encodeComponent(groupId)}';

  /// The absolute path of the age reviews list.
  static const ageReviewsPath = '/home/$ageReviews';

  /// The absolute path of the staff alerts.
  static const alertsPath = '/home/$alerts';

  /// The absolute path of the stop-word list.
  static const stopWordsPath = '/home/$stopWords';
}

/// Registers what opens a case, a case group, an invitation file, the age
/// reviews and the staff alerts in [registry], so a queue row, a prior case
/// or a group member opens its screen (ADMIN-MODULES.md §4). [open] opens an
/// absolute path of the admin router; `apps/admin_app` passes its own
/// router's.
void registerAdminModerationRoutes(
  AdminRouteRegistry registry,
  void Function(String path) open,
) {
  registry
    ..register<AdminCaseRouteContract>(
      (contract) => open(AdminModerationPaths.caseOf(contract.caseId)),
    )
    ..register<AdminCaseGroupRouteContract>(
      (contract) => open(AdminModerationPaths.groupOf(contract.caseGroupId)),
    )
    ..register<AdminInvitationFileRouteContract>(
      (contract) => open(AdminModerationPaths.fileOf(contract.groupId)),
    )
    ..register<AdminAgeReviewsRouteContract>(
      (contract) => open(AdminModerationPaths.ageReviewsPath),
    )
    ..register<AdminStaffAlertsRouteContract>(
      (contract) => open(AdminModerationPaths.alertsPath),
    )
    ..register<AdminUserActionRouteContract>(
      (contract) => open(AdminModerationPaths.userActionOf(contract.userId)),
    )
    ..register<AdminStopWordsRouteContract>(
      (contract) => open(AdminModerationPaths.stopWordsPath),
    );
}
