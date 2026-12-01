import 'package:admin_users/src/common/config/router/admin_users_router.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_access_reason_step.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_consents_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_details_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_header.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_holds_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_stats_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_tabs.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The profile screen body (BRQ-13 S3 step 2, R7): the access-reason step
/// when the profile is not opened from a case, then loading, the profile,
/// or a state: `403` "Not available for your role", a missing user, a case
/// that does not involve the user, no connection, any other failure with a
/// retry. [onBack] leaves the screen.
class UserProfileView extends StatelessWidget {
  const UserProfileView({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<UserProfileBloc, UserProfileState>(
        builder: (context, state) {
          final l10n = context.l10n;
          final bloc = context.read<UserProfileBloc>();
          final opened = state.opened;
          if (state.needsReason) {
            return UserAccessReasonStep(
              onChosen: (reason) =>
                  bloc.add(UserProfileReasonChosenEvent(reason)),
            );
          }
          if (opened != null) {
            return _Profile(
              opened: opened,
              caseId: state.caseId,
              reason: state.reason,
              refreshing: state.status.isLoading,
              onRefresh: () => bloc.add(const UserProfileRefreshedEvent()),
              onBack: onBack,
            );
          }
          final failure = state.failure;
          if (failure == null) {
            return Center(
              child: KezinProgress(
                type: KezinProgressType.circular,
                semanticLabel: l10n.profileLoading,
              ),
            );
          }
          if (failure.isForbidden) return const AdminNotAvailableState();
          final missing = failure.isUserNotFound;
          final linkInvalid = failure.isCaseLinkInvalid;
          final offline = failure is NoConnectionFailure;
          return Center(
            child: KezinStateView(
              type: missing || linkInvalid
                  ? KezinStateViewType.empty
                  : offline
                  ? KezinStateViewType.offline
                  : KezinStateViewType.error,
              title: missing
                  ? l10n.profileNotFoundTitle
                  : linkInvalid
                  ? l10n.profileCaseLinkInvalidTitle
                  : offline
                  ? l10n.profileOfflineTitle
                  : l10n.profileErrorTitle,
              description: missing
                  ? l10n.profileNotFoundDescription
                  : linkInvalid
                  ? l10n.profileCaseLinkInvalidDescription
                  : offline
                  ? l10n.profileOfflineDescription
                  : l10n.profileErrorDescription,
              actionLabel: missing || linkInvalid
                  ? l10n.profileBack
                  : l10n.profileRetry,
              onAction: missing || linkInvalid
                  ? onBack
                  : () => bloc.add(const UserProfileRefreshedEvent()),
            ),
          );
        },
      );
}

class _Profile extends StatelessWidget {
  const _Profile({
    required this.opened,
    required this.caseId,
    required this.reason,
    required this.refreshing,
    required this.onRefresh,
    required this.onBack,
  });

  final OpenedUserProfile opened;
  final String? caseId;
  final UserAccessReason? reason;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = opened.profile;
    final action = AdminUserActionRouteContract(userId: profile.userId);
    // The action opens a case on the user in the background; from a case
    // the moderator acts on that case instead (BRQ-13 S3 step 2, Q12).
    final canAct =
        opened.canApplyAction &&
        caseId == null &&
        context.canOpenAdminRoute(action);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              if (refreshing) KezinProgress(semanticLabel: l10n.profileLoading),
              UserProfileHeader(
                profile: profile,
                refreshing: refreshing,
                onRefresh: onRefresh,
                onBack: onBack,
                onOpenDataRequests:
                    reason == UserAccessReason.dataSubjectRequest &&
                        opened.canOpenDataRequests
                    ? () => context.router.pushPath(
                        AdminUsersPaths.dataRequestsOf(profile.userId),
                      )
                    : null,
                onApplyAction: canAct
                    ? () => context.openAdminRoute(action)
                    : null,
              ),
              Text(
                profile.level.label(l10n),
                style: context.kezinText.bodySmall?.copyWith(
                  color: context.kezinColors.onSurfaceVariant,
                ),
              ),
              UserProfileDetailsSection(profile: profile),
              if (profile.level.showsConsents)
                UserProfileConsentsSection(consents: profile.consents),
              UserProfileHoldsSection(holds: profile.legalHolds),
              UserProfileStatsSection(stats: profile.stats),
              UserProfileTabs(userId: profile.userId),
            ],
          ),
        ),
      ),
    );
  }
}
