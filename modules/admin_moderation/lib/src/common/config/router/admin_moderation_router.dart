import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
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

/// The moderation section, under the path segment of `AdminSection.moderation`:
/// the section's host route with its screens below it. `apps/admin_app` adds it
/// to `AdminAppRouter.sectionRoutes`, which gives the shell its children and
/// tabs; the shell's role gate covers it.
final List<AutoRoute> adminModerationRoutes = [
  AutoRoute(
    page: adminModerationShellRoute.page,
    path: AdminSection.moderation.segment,
    children: [
      AdminSectionScreenRoute(
        page: AdminQueueRoute.page,
        path: AdminModerationNavigationPaths.queueSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminCaseRoute.page,
        path: AdminModerationPaths.caseSegment,
      ),
      AutoRoute(
        page: AdminUserActionRoute.page,
        path: AdminModerationPaths.userActionSegment,
      ),
      AutoRoute(
        page: AdminCaseGroupRoute.page,
        path: AdminModerationNavigationPaths.groupSegment,
      ),
      AutoRoute(
        page: AdminInvitationFileRoute.page,
        path: AdminModerationNavigationPaths.fileSegment,
      ),
      AdminSectionScreenRoute(
        page: AdminAgeReviewsRoute.page,
        path: AdminModerationNavigationPaths.ageReviewsSegment,
      ),
      AdminSectionScreenRoute(
        page: AdminStaffAlertsRoute.page,
        path: AdminModerationNavigationPaths.alertsSegment,
      ),
      AdminSectionScreenRoute(
        page: AdminStopWordsRoute.page,
        path: AdminModerationNavigationPaths.stopWordsSegment,
      ),
    ],
  ),
];
