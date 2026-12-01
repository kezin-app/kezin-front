// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminUsersLocalizationsEn extends AdminUsersLocalizations {
  AdminUsersLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get usersTitle => 'Users';

  @override
  String get usersRefresh => 'Refresh';

  @override
  String get usersSearchHint => 'Phone, display name, user ID or event ID';

  @override
  String get usersSearch => 'Search';

  @override
  String get usersSearchHelp =>
      'A search by phone is recorded in the access log with the masked number.';

  @override
  String get usersSearchByLabel => 'Search by';

  @override
  String get usersSearchByAuto => 'Automatic';

  @override
  String get usersSearchByPhone => 'Phone';

  @override
  String get usersSearchByDisplayName => 'Display name';

  @override
  String get usersSearchByUserId => 'User ID';

  @override
  String get usersSearchByEventId => 'Event ID';

  @override
  String get usersFilters => 'Filters';

  @override
  String usersFiltersWithCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get usersFiltersSubtitle => 'Narrow the list of users';

  @override
  String get usersFiltersReset => 'Reset';

  @override
  String get usersFiltersApply => 'Apply';

  @override
  String get usersFilterStatus => 'User status';

  @override
  String get usersFilterStatusAll => 'All statuses';

  @override
  String get usersFilterStatusActive => 'Active';

  @override
  String get usersFilterStatusBlocked => 'Blocked';

  @override
  String get usersColumnName => 'Display name';

  @override
  String get usersColumnPhone => 'Phone';

  @override
  String get usersColumnStatus => 'Status';

  @override
  String get usersColumnRegistered => 'Registered';

  @override
  String get usersErasedName => 'Erased account';

  @override
  String get usersNoPhone => 'No phone';

  @override
  String usersPhoneMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get usersStatusActive => 'Active';

  @override
  String get usersStatusSuspended => 'Suspended';

  @override
  String get usersStatusBanned => 'Banned';

  @override
  String get usersStatusDeletionRequested => 'Deletion requested';

  @override
  String get usersStatusDeleted => 'Deleted';

  @override
  String get usersEmptyTitle => 'No users found';

  @override
  String get usersEmptyDescription => 'There are no accounts yet.';

  @override
  String get usersEmptyFilteredDescription =>
      'Nothing matches this search or filter. Check the text and the search type.';

  @override
  String get usersErrorTitle => 'The users could not be loaded';

  @override
  String get usersErrorDescription => 'Try again in a moment.';

  @override
  String get usersOfflineTitle => 'No connection';

  @override
  String get usersOfflineDescription => 'Check your connection and try again.';

  @override
  String get usersSearchRefusedTitle => 'This search cannot be run';

  @override
  String get usersErrorSearchInvalid =>
      'The search text does not fit the search type: a phone is written with the country code (+7…), an ID is a UUID, and the text is up to 100 characters.';

  @override
  String get usersRetry => 'Try again';

  @override
  String get usersOpenUnavailable => 'The profile is not available yet.';

  @override
  String usersPagination(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get profileTitle => 'User profile';

  @override
  String get profileBack => 'Back';

  @override
  String get profileRefresh => 'Refresh';

  @override
  String get profileApplyAction => 'Apply action';

  @override
  String get profileApplyActionSemantics =>
      'Apply a moderation action to this user';

  @override
  String get profileActionUnavailable =>
      'Applying an action is not available yet.';

  @override
  String get profileReasonTitle => 'Why do you open this profile?';

  @override
  String get profileReasonDescription =>
      'The reason is written to the access log with your name and the time.';

  @override
  String get profileReasonCaseReview => 'Case review';

  @override
  String get profileReasonDataSubjectRequest => 'Data-subject request';

  @override
  String get profileReasonAuthorityRequest => 'Authority request';

  @override
  String get profileReasonUserSupport => 'User support';

  @override
  String get profileReasonLegalHoldReview => 'Legal hold review';

  @override
  String get profileReasonOpen => 'Open profile';

  @override
  String get profileLoading => 'Loading the profile';

  @override
  String get profileNotFoundTitle => 'User not found';

  @override
  String get profileNotFoundDescription => 'The account does not exist.';

  @override
  String get profileCaseLinkInvalidTitle =>
      'This case does not involve the user';

  @override
  String get profileCaseLinkInvalidDescription =>
      'Open the profile from a case of the reporter or the reported user.';

  @override
  String get profileErrorTitle => 'The profile could not be loaded';

  @override
  String get profileErrorDescription => 'Try again in a moment.';

  @override
  String get profileOfflineTitle => 'No connection';

  @override
  String get profileOfflineDescription =>
      'Check your connection and try again.';

  @override
  String get profileRetry => 'Try again';

  @override
  String get profileLevelFull =>
      'Your role sees the full phone and the consents.';

  @override
  String get profileLevelCaseLinked =>
      'Your role sees the masked phone and the consents of a user in your case.';

  @override
  String get profileLevelBasic =>
      'Your role sees the masked phone and no consents.';

  @override
  String get profileSectionDetails => 'Details';

  @override
  String get profileFactStatus => 'Status';

  @override
  String get profileFactStatusUntil => 'Status until';

  @override
  String get profileFactStatusReason => 'Reason';

  @override
  String get profileFactPhone => 'Phone';

  @override
  String get profileFactPhoneState => 'Phone confirmation';

  @override
  String get profilePhoneConfirmed => 'Confirmed';

  @override
  String get profilePhoneNotConfirmed => 'Not confirmed';

  @override
  String get profileFactSignIn => 'Sign-in methods';

  @override
  String get profileSignInSms => 'SMS';

  @override
  String get profileSignInApple => 'Apple';

  @override
  String get profileSignInGoogle => 'Google';

  @override
  String get profileFactRegistered => 'Registered';

  @override
  String get profileFactCommercial => 'Commercial badge';

  @override
  String get profileFactDeletionDue => 'Erased on';

  @override
  String get profileYes => 'Yes';

  @override
  String get profileNo => 'No';

  @override
  String get profileSectionConsents => 'Consents';

  @override
  String get profileConsentC1 => 'C1 · Personal data';

  @override
  String get profileConsentC2 => 'C2 · Location';

  @override
  String get profileConsentC5 => 'C5 · Marketing';

  @override
  String get profileConsentGiven => 'Given';

  @override
  String get profileConsentWithdrawn => 'Withdrawn';

  @override
  String profileConsentLine(String state, String time, String versions) {
    return '$state · $time · version $versions';
  }

  @override
  String get profileSectionHolds => 'Legal holds';

  @override
  String get profileNoHolds => 'No legal holds.';

  @override
  String profileHoldLine(String reason, String time, String by) {
    return '$reason · placed $time by $by';
  }

  @override
  String profileHoldReleased(String time) {
    return 'Released $time';
  }

  @override
  String get profileHoldActive => 'Active';

  @override
  String get profileSectionStats => 'Reputation and reliability';

  @override
  String get profileStatCreated => 'Events created';

  @override
  String get profileStatHeld => 'Events held';

  @override
  String get profileStatAttended => 'Events attended';

  @override
  String get profileStatCancellations => 'Cancellations in 90 days';

  @override
  String get profileStatAttendance => 'Attendance';

  @override
  String get profileStatReliability => 'Reliability';

  @override
  String get profileStatNoData => 'Not enough data';

  @override
  String profileStatPercent(int value) {
    return '$value %';
  }

  @override
  String profileStatReliabilityRestricted(int value) {
    return '$value %, restricted by reliability';
  }

  @override
  String get profileTabBlocks => 'Blocks';

  @override
  String get profileTabReports => 'Reports';

  @override
  String get profileTabHistory => 'Moderation history';

  @override
  String get profileTabOrganized => 'Events organized';

  @override
  String get profileTabJoined => 'Events joined';

  @override
  String get profileTabsLabel => 'Lists of the profile';

  @override
  String get profileDirectionBy => 'By this user';

  @override
  String get profileDirectionAgainst => 'Against this user';

  @override
  String get profileColumnItem => 'Item';

  @override
  String get profileColumnDetails => 'Details';

  @override
  String get profileColumnStatus => 'Status';

  @override
  String get profileColumnDate => 'Date';

  @override
  String get profileTabEmptyTitle => 'Nothing here';

  @override
  String get profileTabEmptyDescription =>
      'This list has no rows for the user.';

  @override
  String get profileTabErrorTitle => 'This list could not be loaded';

  @override
  String get profileTabErrorDescription => 'Try again in a moment.';

  @override
  String get profileTabForbiddenTitle => 'Not available for your role';

  @override
  String get profileTabForbiddenDescription =>
      'Ask a colleague with a wider role.';

  @override
  String get profileValueReceived => 'Received';

  @override
  String get profileValueTriaged => 'Triaged';

  @override
  String get profileValueDecided => 'Decided';

  @override
  String get profileValueAnswered => 'Answered';

  @override
  String get profileValueAppealed => 'Appealed';

  @override
  String get profileValueClosed => 'Closed';

  @override
  String get profileValueActive => 'Active';

  @override
  String get profileValueScheduled => 'Scheduled';

  @override
  String get profileValueEnded => 'Ended';

  @override
  String get profileValueReverted => 'Reverted';

  @override
  String get profileValueDraft => 'Draft';

  @override
  String get profileValueUnderReview => 'Under review';

  @override
  String get profileValuePublished => 'Published';

  @override
  String get profileValueHidden => 'Hidden';

  @override
  String get profileValueCancelled => 'Cancelled';

  @override
  String get profileValueCompleted => 'Completed';

  @override
  String get profileValueGoing => 'Going';

  @override
  String get profileValuePending => 'Pending';

  @override
  String get profileValueDeclined => 'Declined';

  @override
  String get profileValueExpired => 'Expired';

  @override
  String get profileValueLeft => 'Left';

  @override
  String get profileValueWaiting => 'Waiting list';

  @override
  String get profileValuePromoted => 'Promoted';

  @override
  String get profileValueWarn => 'Warning';

  @override
  String get profileValueRestrict => 'Restriction';

  @override
  String get profileValueSuspend => 'Suspension';

  @override
  String get profileValueBan => 'Ban';

  @override
  String get profileValueRestore => 'Restore';

  @override
  String get profileValueHideContent => 'Content hidden';

  @override
  String get profileValueRemoveContent => 'Content removed';

  @override
  String get profileValueHideProfilePhoto => 'Profile photo hidden';

  @override
  String get profileValueUnpublishEvent => 'Event unpublished';

  @override
  String get profileValueCancelEvent => 'Event cancelled';

  @override
  String get profileValueApproveEvent => 'Event approved';

  @override
  String get profileValueDeclineEvent => 'Event declined';

  @override
  String get profileValueLiftAutomatedDecision => 'Automated decision lifted';
}
