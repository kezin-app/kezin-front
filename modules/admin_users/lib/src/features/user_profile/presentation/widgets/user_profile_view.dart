import 'package:admin_users/src/common/config/constants/admin_users_navigation_paths.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/widgets/user_reason_dialog.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/place_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/commercial_badge_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/legal_hold_place_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/legal_hold_release_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_access_reason_step.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_commercial_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_consents_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_details_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_header.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_holds_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_stats_section.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_tabs.dart';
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
              loading: state.status.isLoading,
              refreshing: state.refreshing,
              onRefresh: () =>
                  bloc.add(const UserProfileRefreshedEvent(fromButton: true)),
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
    required this.loading,
    required this.refreshing,
    required this.onRefresh,
    required this.onBack,
  });

  final OpenedUserProfile opened;
  final String? caseId;
  final UserAccessReason? reason;
  final bool loading;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onBack;

  Future<void> _placeHold(BuildContext context, String userId) async {
    final l10n = context.l10n;
    final bloc = context.read<UserProfileBloc>();
    final placed =
        await UserReasonDialog.show<
          LegalHoldPlaceBloc,
          PlaceLegalHoldParams,
          UserLegalHold
        >(
          context,
          title: l10n.profileHoldPlaceTitle,
          description: l10n.profileHoldPlaceDescription,
          submitLabel: l10n.profileHoldPlaceSubmit,
          maxLength: AdminUsersRules.holdReasonMaxLength,
          params: (reason) =>
              PlaceLegalHoldParams(userId: userId, reason: reason),
        );
    if (placed == null || !context.mounted) return;
    KezinSnackbar.show(context, message: l10n.profileHoldPlaced);
    bloc.add(const UserProfileRefreshedEvent());
  }

  Future<void> _releaseHold(
    BuildContext context,
    String userId,
    UserLegalHold hold,
  ) async {
    final l10n = context.l10n;
    final bloc = context.read<UserProfileBloc>();
    final released =
        await UserReasonDialog.show<
          LegalHoldReleaseBloc,
          ReleaseLegalHoldParams,
          UserLegalHold
        >(
          context,
          title: l10n.profileHoldReleaseTitle,
          description: l10n.profileHoldReleaseDescription(hold.reason),
          submitLabel: l10n.profileHoldReleaseSubmit,
          params: (reason) => ReleaseLegalHoldParams(
            userId: userId,
            holdId: hold.holdId,
            reason: reason,
          ),
        );
    if (released == null || !context.mounted) return;
    KezinSnackbar.show(context, message: l10n.profileHoldReleasedSnack);
    bloc.add(const UserProfileRefreshedEvent());
  }

  Future<void> _setCommercial(
    BuildContext context,
    String userId,
    bool isCommercial,
  ) async {
    final l10n = context.l10n;
    final bloc = context.read<UserProfileBloc>();
    final done =
        await UserReasonDialog.show<
          CommercialBadgeBloc,
          CommercialBadgeParams,
          CommercialBadge
        >(
          context,
          title: isCommercial
              ? l10n.profileCommercialSetTitle
              : l10n.profileCommercialClearTitle,
          description: isCommercial
              ? l10n.profileCommercialSetDescription
              : l10n.profileCommercialClearDescription,
          submitLabel: isCommercial
              ? l10n.profileCommercialSet
              : l10n.profileCommercialClear,
          params: (reason) => CommercialBadgeParams(
            userId: userId,
            isCommercial: isCommercial,
            reason: reason,
          ),
        );
    if (done == null || !context.mounted) return;
    KezinSnackbar.show(
      context,
      message: isCommercial
          ? l10n.profileCommercialWasSet
          : l10n.profileCommercialWasCleared,
    );
    bloc.add(const UserProfileRefreshedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = opened.profile;
    // The action opens a case on the user in the background; from a case
    // the moderator acts on that case instead (BRQ-13 S3 step 2, Q12).
    final canAct = opened.canApplyAction && caseId == null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              if (loading && !refreshing)
                KezinProgress(semanticLabel: l10n.profileLoading),
              UserProfileHeader(
                profile: profile,
                loading: loading,
                refreshing: refreshing,
                onRefresh: onRefresh,
                onBack: onBack,
                onOpenDataRequests:
                    reason == UserAccessReason.dataSubjectRequest &&
                        opened.canOpenDataRequests
                    ? () => context.openAdminPath(
                        AdminUsersNavigationPaths.dataRequestsOf(
                          profile.userId,
                        ),
                      )
                    : null,
                onApplyAction: canAct
                    ? () => context.openAdminPath(
                        AdminModerationPaths.userActionOf(profile.userId),
                      )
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
              UserProfileHoldsSection(
                holds: profile.legalHolds,
                onPlace: opened.canManageHolds
                    ? () => _placeHold(context, profile.userId)
                    : null,
                onRelease: opened.canManageHolds
                    ? (hold) => _releaseHold(context, profile.userId, hold)
                    : null,
              ),
              UserProfileCommercialSection(
                profile: profile,
                onChange: opened.canSetCommercial
                    ? (set) => _setCommercial(context, profile.userId, set)
                    : null,
              ),
              UserProfileStatsSection(stats: profile.stats),
              UserProfileTabs(userId: profile.userId),
            ],
          ),
        ),
      ),
    );
  }
}
