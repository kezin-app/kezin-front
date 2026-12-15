import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:core/core.dart';

extension UserAccessReasonLabelX on UserAccessReason {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    UserAccessReason.caseReview => l10n.profileReasonCaseReview,
    UserAccessReason.dataSubjectRequest => l10n.profileReasonDataSubjectRequest,
    UserAccessReason.authorityRequest => l10n.profileReasonAuthorityRequest,
    UserAccessReason.userSupport => l10n.profileReasonUserSupport,
    UserAccessReason.legalHoldReview => l10n.profileReasonLegalHoldReview,
  };
}

extension UserPrivacyLevelLabelX on UserPrivacyLevel {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    UserPrivacyLevel.full => l10n.profileLevelFull,
    UserPrivacyLevel.caseLinked => l10n.profileLevelCaseLinked,
    UserPrivacyLevel.basic => l10n.profileLevelBasic,
  };
}

extension UserSignInMethodLabelX on UserSignInMethod {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    UserSignInMethod.sms => l10n.profileSignInSms,
    UserSignInMethod.apple => l10n.profileSignInApple,
    UserSignInMethod.google => l10n.profileSignInGoogle,
  };
}

extension UserConsentTypeLabelX on UserConsentType {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    UserConsentType.c1 => l10n.profileConsentC1,
    UserConsentType.c2 => l10n.profileConsentC2,
    UserConsentType.c5 => l10n.profileConsentC5,
  };
}

extension UserConsentStateLabelX on UserConsentState {
  String label(AdminUsersLocalizations l10n) {
    if (granted) return l10n.profileConsentGiven;
    return withdrawn
        ? l10n.profileConsentWithdrawn
        : l10n.profileConsentNotGiven;
  }

  /// The record in words: its state and time, then its documents.
  List<String> lines(
    AdminUsersLocalizations l10n,
    AdminUsersFormatter format,
  ) => [
    if (recordedAt case final recordedAt?)
      l10n.profileConsentLine(label(l10n), format.dateTime(recordedAt))
    else
      label(l10n),
    for (final document in documents)
      l10n.profileConsentDocument(document.name(l10n), document.version),
  ];
}

extension UserConsentDocumentLabelX on UserConsentDocument {
  /// The name of the legal document; an unknown type keeps its code.
  String name(AdminUsersLocalizations l10n) => switch (documentType) {
    'terms_of_service' => l10n.profileDocumentTermsOfService,
    'privacy_policy' => l10n.profileDocumentPrivacyPolicy,
    'personal_data_consent' => l10n.profileDocumentPersonalData,
    'consent_c2_location' => l10n.profileDocumentLocation,
    'consent_c5_marketing' => l10n.profileDocumentMarketing,
    'community_rules' => l10n.profileDocumentCommunityRules,
    'organizer_terms' => l10n.profileDocumentOrganizerTerms,
    'moderation_policy' => l10n.profileDocumentModerationPolicy,
    _ => documentType,
  };
}

/// The tabs of the profile screen: five, with by and against of blocks and
/// of reports chosen inside their tab.
enum UserProfileTabGroup {
  blocks([UserProfileTab.blocksBy, UserProfileTab.blocksAgainst]),
  reports([UserProfileTab.reportsBy, UserProfileTab.reportsAgainst]),
  history([UserProfileTab.moderationHistory]),
  organized([UserProfileTab.eventsOrganized]),
  joined([UserProfileTab.eventsJoined]);

  const UserProfileTabGroup(this.tabs);

  final List<UserProfileTab> tabs;

  UserProfileTab get first => tabs.first;

  String label(AdminUsersLocalizations l10n) => switch (this) {
    blocks => l10n.profileTabBlocks,
    reports => l10n.profileTabReports,
    history => l10n.profileTabHistory,
    organized => l10n.profileTabOrganized,
    joined => l10n.profileTabJoined,
  };
}

extension UserProfileTabLabelX on UserProfileTab {
  /// The direction of a blocks or reports list, or null for the others.
  String? directionLabel(AdminUsersLocalizations l10n) => switch (this) {
    UserProfileTab.blocksBy ||
    UserProfileTab.reportsBy => l10n.profileDirectionBy,
    UserProfileTab.blocksAgainst ||
    UserProfileTab.reportsAgainst => l10n.profileDirectionAgainst,
    _ => null,
  };
}

extension UserTabValueLabelX on String {
  /// The text of a server value of a profile list (a status, an action
  /// type); an unknown value is shown as the server sent it.
  String valueLabel(AdminUsersLocalizations l10n) => switch (this) {
    'received' => l10n.profileValueReceived,
    'triaged' => l10n.profileValueTriaged,
    'decided' => l10n.profileValueDecided,
    'answered' => l10n.profileValueAnswered,
    'appealed' => l10n.profileValueAppealed,
    'closed' => l10n.profileValueClosed,
    'active' => l10n.profileValueActive,
    'scheduled' => l10n.profileValueScheduled,
    'ended' => l10n.profileValueEnded,
    'reverted' => l10n.profileValueReverted,
    'draft' => l10n.profileValueDraft,
    'under_review' => l10n.profileValueUnderReview,
    'published' => l10n.profileValuePublished,
    'hidden' => l10n.profileValueHidden,
    'cancelled' => l10n.profileValueCancelled,
    'completed' => l10n.profileValueCompleted,
    'going' => l10n.profileValueGoing,
    'pending' => l10n.profileValuePending,
    'declined' => l10n.profileValueDeclined,
    'expired' => l10n.profileValueExpired,
    'left' => l10n.profileValueLeft,
    'waiting' => l10n.profileValueWaiting,
    'promoted' => l10n.profileValuePromoted,
    'warn' => l10n.profileValueWarn,
    'restrict' => l10n.profileValueRestrict,
    'suspend' => l10n.profileValueSuspend,
    'ban' => l10n.profileValueBan,
    'restore' => l10n.profileValueRestore,
    'hide_content' => l10n.profileValueHideContent,
    'remove_content' => l10n.profileValueRemoveContent,
    'hide_profile_photo' => l10n.profileValueHideProfilePhoto,
    'unpublish_event' => l10n.profileValueUnpublishEvent,
    'cancel_event' => l10n.profileValueCancelEvent,
    'approve_event' => l10n.profileValueApproveEvent,
    'decline_event' => l10n.profileValueDeclineEvent,
    'lift_automated_decision' => l10n.profileValueLiftAutomatedDecision,
    _ => this,
  };
}

/// What the server's stable error codes of the profile say to staff (never
/// the server's message text).
extension UserProfileFailureX on Failure {
  String? get profileErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  bool get isUserNotFound => profileErrorCode == 'USER_NOT_FOUND';

  bool get isCaseLinkInvalid => profileErrorCode == 'ADMIN_CASE_LINK_INVALID';
}
