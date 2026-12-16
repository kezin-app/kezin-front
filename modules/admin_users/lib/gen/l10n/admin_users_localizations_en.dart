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
  String get usersScreensLabel => 'Users section screens';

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
  String get profileBack => 'Back';

  @override
  String get profileRefresh => 'Refresh';

  @override
  String get profileApplyAction => 'Apply action';

  @override
  String get profileApplyActionSemantics =>
      'Apply a moderation action to this user';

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
  String get profileConsentWithdrawn => 'Not given (withdrawn)';

  @override
  String profileConsentLine(String state, String time) {
    return '$state · $time';
  }

  @override
  String get profileConsentNotGiven => 'Not given';

  @override
  String get profileConsentEarlier => 'Earlier records';

  @override
  String profileConsentDocument(String name, String version) {
    return '$name · version $version';
  }

  @override
  String get profileDocumentTermsOfService => 'Terms of service';

  @override
  String get profileDocumentPrivacyPolicy => 'Privacy policy';

  @override
  String get profileDocumentPersonalData =>
      'Consent to personal data processing';

  @override
  String get profileDocumentLocation => 'Location consent';

  @override
  String get profileDocumentMarketing => 'Marketing consent';

  @override
  String get profileDocumentCommunityRules => 'Community rules';

  @override
  String get profileDocumentOrganizerTerms => 'Organizer terms';

  @override
  String get profileDocumentModerationPolicy => 'Moderation policy';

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

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get reasonLabel => 'Reason';

  @override
  String reasonHelper(int max) {
    return '$max characters at most, at least 5. It is recorded with the action.';
  }

  @override
  String reasonError(int max) {
    return 'Enter a reason of 5 to $max characters.';
  }

  @override
  String get failTitle => 'The request did not go through';

  @override
  String get failForbidden => 'This is not available for your role.';

  @override
  String get failOffline => 'No connection. Check the network and try again.';

  @override
  String get failValidation => 'Check the entered values and try again.';

  @override
  String get failUserNotFound => 'This user was not found.';

  @override
  String get failGeneric => 'Something went wrong. Try again.';

  @override
  String get failDsrPhoneMissing =>
      'This account has no registered phone, so a code cannot be sent. The person uses the export or deletion in the app instead.';

  @override
  String get failDsrAlreadyOpen =>
      'A request for this person is already open. Finish or wait for it first.';

  @override
  String get failOtpDeliveryFailed =>
      'The code could not be sent. Try again in a moment.';

  @override
  String get failOtpCodeInvalid =>
      'The code is wrong. After five wrong codes the request is rejected.';

  @override
  String get failDsrVerificationExpired =>
      'The code expired or the request was rejected. It can never be executed; register a new one.';

  @override
  String get failDsrInvalidState =>
      'The request is in another state now. The list was reloaded.';

  @override
  String get failDsrNotFound => 'The request was not found.';

  @override
  String get failDsrNotVerified =>
      'The request is not verified yet. Enter the code first.';

  @override
  String get failDeletionAlreadyRequested =>
      'A deletion of this account is already running.';

  @override
  String get profileDataRequests => 'Data requests';

  @override
  String get dsrTitle => 'Data-subject requests';

  @override
  String get dsrSubtitle =>
      'Export and deletion requests received outside the app';

  @override
  String get dsrCreate => 'New request';

  @override
  String get dsrCreateSemantics => 'Register a data-subject request';

  @override
  String get dsrColumnType => 'Type';

  @override
  String get dsrColumnState => 'Verification';

  @override
  String get dsrColumnReceived => 'Received';

  @override
  String get dsrColumnDue => 'Due';

  @override
  String get dsrColumnJob => 'Job';

  @override
  String get dsrColumnActions => 'Actions';

  @override
  String get dsrNoDueDate => 'Not started';

  @override
  String get dsrEmptyTitle => 'No requests';

  @override
  String get dsrEmptyDescription =>
      'No data-subject request was registered for this person.';

  @override
  String get dsrKeptNote =>
      'Data tied to an open complaint or a legal hold is kept with restricted access when a deletion runs; see the deletions list.';

  @override
  String get dsrKindExport => 'Data export';

  @override
  String get dsrKindDeletion => 'Account deletion';

  @override
  String get dsrKindLabel => 'Request type';

  @override
  String get dsrChannelLabel => 'Received by';

  @override
  String get dsrChannelEmail => 'E-mail';

  @override
  String get dsrChannelLetter => 'Letter';

  @override
  String get dsrChannelPhoneCall => 'Phone call';

  @override
  String get dsrChannelOther => 'Other';

  @override
  String get dsrNoteLabel => 'Note (optional)';

  @override
  String get dsrStatusAwaiting => 'Waiting for code';

  @override
  String get dsrStatusVerified => 'Verified';

  @override
  String get dsrStatusExecuted => 'Executed';

  @override
  String get dsrStatusRejected => 'Rejected';

  @override
  String get dsrJobAwaiting =>
      'A code was sent to the registered phone; it works for 30 minutes.';

  @override
  String get dsrJobVerified => 'Ready to run';

  @override
  String get dsrJobRejected => 'Rejected: it can never be executed.';

  @override
  String dsrJobExportStarted(String date) {
    return 'Export started, due $date. The JSON file is delivered in the app.';
  }

  @override
  String dsrJobDeletionStarted(String date) {
    return 'Sign-in blocked, erasure due $date. Data tied to a complaint or legal hold is kept.';
  }

  @override
  String get dsrCreateTitle => 'Register a data-subject request';

  @override
  String get dsrCreateDescription =>
      'A code is sent to the phone registered on the account. The person reads it back to you.';

  @override
  String get dsrCreateSubmit => 'Register and send code';

  @override
  String get dsrCodeSent => 'Code sent to the registered phone';

  @override
  String get dsrEnterCode => 'Enter code';

  @override
  String get dsrVerifyTitle => 'Enter the code';

  @override
  String get dsrVerifyDescription =>
      'Ask the person for the six-digit code. After five wrong codes or 30 minutes the request is rejected for good.';

  @override
  String get dsrVerifySubmit => 'Verify';

  @override
  String get dsrCodeLabel => 'Code';

  @override
  String get dsrCodeHelper => 'Six digits';

  @override
  String get dsrCodeSemantics =>
      'Six-digit verification code the person read back';

  @override
  String get dsrVerified => 'The request is verified';

  @override
  String get dsrExecuteExport => 'Export data';

  @override
  String get dsrExecuteDeletion => 'Execute deletion';

  @override
  String get dsrExecuteExportTitle => 'Export the data?';

  @override
  String get dsrExecuteExportDescription =>
      'A machine-readable JSON file is prepared and delivered to the person in the app within 10 working days.';

  @override
  String get dsrExecuteDeletionTitle => 'Execute the deletion?';

  @override
  String get dsrExecuteDeletionDescription =>
      'Sign-in is blocked at once and the erasure completes within 15 working days. Data tied to an open complaint or a legal hold is kept with restricted access. This cannot be undone.';

  @override
  String get dsrExportStarted => 'Export started';

  @override
  String get dsrDeletionStarted => 'Deletion started: sign-in is blocked';

  @override
  String get failLegalHoldNotFound => 'This legal hold was not found.';

  @override
  String get failLegalHoldAlreadyReleased =>
      'This legal hold was already released.';

  @override
  String get profileHoldPlace => 'Place legal hold';

  @override
  String get profileHoldRelease => 'Release';

  @override
  String profileHoldReleaseSemantics(String reason) {
    return 'Release the legal hold: $reason';
  }

  @override
  String get profileHoldPlaceTitle => 'Place a legal hold';

  @override
  String get profileHoldPlaceDescription =>
      'The data stays out of erasure while a complaint or an authority matter is open. A running deletion shows as partially held.';

  @override
  String get profileHoldPlaceSubmit => 'Place hold';

  @override
  String get profileHoldPlaced => 'The legal hold was placed';

  @override
  String get profileHoldReleaseTitle => 'Release the legal hold';

  @override
  String profileHoldReleaseDescription(String reason) {
    return 'The hold \"$reason\" ends. A deletion that was partially held resumes erasure of this scope on its next run.';
  }

  @override
  String get profileHoldReleaseSubmit => 'Release hold';

  @override
  String get profileHoldReleasedSnack => 'The legal hold was released';

  @override
  String get usersLinkDeletions => 'Deletions';

  @override
  String get deletionTitle => 'Deletions';

  @override
  String get deletionSubtitle =>
      'Every deletion job against its 15-working-day deadline';

  @override
  String get deletionEmptyTitle => 'No deletions';

  @override
  String get deletionEmptyDescription => 'No deletion job exists.';

  @override
  String get deletionColumnUser => 'Account';

  @override
  String get deletionColumnStarted => 'Started by';

  @override
  String get deletionColumnStatus => 'Status';

  @override
  String get deletionColumnDue => 'Due';

  @override
  String get deletionColumnHeld => 'Held scopes';

  @override
  String deletionUserRef(String id) {
    return '…$id';
  }

  @override
  String get deletionDueSoon => 'Due soon';

  @override
  String get deletionNothingHeld => 'Nothing held';

  @override
  String get deletionStatusRequested => 'Requested';

  @override
  String get deletionStatusSignInBlocked => 'Sign-in blocked';

  @override
  String get deletionStatusCompleted => 'Completed';

  @override
  String get deletionStatusPartiallyHeld => 'Partially held';

  @override
  String get deletionSourceUser => 'User';

  @override
  String get deletionSourceStaff => 'Staff';

  @override
  String get deletionReasonUserRequest => 'User request';

  @override
  String get deletionReasonConsentWithdrawn => 'Consent withdrawn';

  @override
  String get deletionReasonDataSubjectRequest => 'Data-subject request';

  @override
  String get deletionReasonUnderAge => 'Under age';

  @override
  String get profileSectionCommercial => 'Commercial badge';

  @override
  String get profileCommercialNotSet => 'The badge is not set.';

  @override
  String get profileCommercialSetByUser => 'The badge is set by the user.';

  @override
  String get profileCommercialSetByModerator =>
      'The badge is set by a moderator.';

  @override
  String get profileCommercialHelp =>
      'The user cannot turn off a badge set by a moderator. To warn the user instead, apply an action through a case.';

  @override
  String get profileCommercialSet => 'Set badge';

  @override
  String get profileCommercialClear => 'Clear badge';

  @override
  String get profileCommercialSetTitle => 'Set the Commercial badge';

  @override
  String get profileCommercialSetDescription =>
      'Use it for a user who charges outside the app. The change is recorded with your reason.';

  @override
  String get profileCommercialClearTitle => 'Clear the Commercial badge';

  @override
  String get profileCommercialClearDescription =>
      'The badge is removed from the profile. The change is recorded with your reason.';

  @override
  String get profileCommercialWasSet => 'The badge was set';

  @override
  String get profileCommercialWasCleared => 'The badge was cleared';

  @override
  String get failStaffEmailTaken =>
      'An account with this e-mail already exists.';

  @override
  String get failStaffEmergencyRole =>
      'The emergency admin account must have the super admin role.';

  @override
  String get failStaffSelfChange =>
      'You cannot change your own role or disable your own account.';

  @override
  String get failStaffLastSuperAdmin =>
      'The last active super admin cannot be demoted or disabled.';

  @override
  String get failStaffNotFound => 'This staff account was not found.';

  @override
  String get usersLinkStaff => 'Staff accounts';

  @override
  String get staffTitle => 'Staff accounts';

  @override
  String get staffSubtitle => 'Who has access to the admin, with which role';

  @override
  String get staffEmptyTitle => 'No staff accounts';

  @override
  String get staffEmptyDescription => 'Create the first staff account.';

  @override
  String get staffCreate => 'Create account';

  @override
  String get staffColumnName => 'Name';

  @override
  String get staffColumnEmail => 'E-mail';

  @override
  String get staffColumnRole => 'Role';

  @override
  String get staffColumnState => 'State';

  @override
  String get staffColumnLastSignIn => 'Last sign-in';

  @override
  String get staffColumnActions => 'Actions';

  @override
  String get staffNeverSignedIn => 'Never';

  @override
  String get staffEmergencyMarker => 'Emergency';

  @override
  String get staffRoleSuperAdmin => 'Super admin';

  @override
  String get staffRoleAdmin => 'Admin';

  @override
  String get staffRoleModerator => 'Moderator';

  @override
  String get staffRoleSupport => 'Support';

  @override
  String get staffStateInvited => 'Invited';

  @override
  String get staffStateActive => 'Active';

  @override
  String get staffStateLocked => 'Locked';

  @override
  String get staffStateDisabled => 'Disabled';

  @override
  String staffActionSemantics(String action, String name) {
    return '$action: $name';
  }

  @override
  String get staffDisableAction => 'Disable';

  @override
  String get staffEnableAction => 'Enable';

  @override
  String get staffCreateTitle => 'Create a staff account';

  @override
  String get staffCreateDescription =>
      'The new member gets a one-time link to set a password. It is shown once, after you create the account.';

  @override
  String get staffCreateSubmit => 'Create account';

  @override
  String get staffEmailLabel => 'E-mail';

  @override
  String get staffEmailInvalid =>
      'Enter an email address, for example name@example.com';

  @override
  String get staffNameInvalid => 'Enter 2 to 40 characters';

  @override
  String get staffNameLabel => 'Display name';

  @override
  String get staffNameHelper => '2 to 40 characters';

  @override
  String get staffRoleLabel => 'Role';

  @override
  String get staffEmergencyLabel => 'Emergency admin account';

  @override
  String get staffEmergencyDescription => 'Only with the super admin role.';

  @override
  String get staffNewRoleLabel => 'New role';

  @override
  String get staffRoleChangeTitle => 'Change the role';

  @override
  String staffRoleChangeDescription(String name) {
    return 'Choose the new role of $name. The change is recorded with your reason.';
  }

  @override
  String get staffRoleChangeSubmit => 'Change role';

  @override
  String get staffRoleChanged => 'The role was changed';

  @override
  String get staffDisableTitle => 'Disable the account';

  @override
  String staffDisableDescription(String name) {
    return '$name can no longer sign in and every session is ended.';
  }

  @override
  String get staffDisableSubmit => 'Disable';

  @override
  String get staffDisabled => 'The account was disabled';

  @override
  String get staffEnableTitle => 'Enable the account';

  @override
  String staffEnableDescription(String name) {
    return '$name can sign in again with the current password.';
  }

  @override
  String get staffEnableSubmit => 'Enable';

  @override
  String get staffEnabled => 'The account was enabled';

  @override
  String get staffRevokeTitle => 'Sign out everywhere';

  @override
  String staffRevokeDescription(String name) {
    return 'Every session of $name ends at once.';
  }

  @override
  String get staffRevokeSubmit => 'Sign out';

  @override
  String get staffRevoked => 'The member was signed out everywhere';

  @override
  String get staffReissueTitle => 'Issue a new setup link';

  @override
  String staffReissueDescription(String name) {
    return 'For a forgotten password. The password of $name stops working at once, earlier links are voided and every session ends. The new link is shown once.';
  }

  @override
  String get staffReissueSubmit => 'Issue link';

  @override
  String get staffReissued => 'A new setup link was issued';

  @override
  String get staffLinkTitle => 'Setup link';

  @override
  String staffLinkDescription(String name, String expires) {
    return 'Hand this link to $name privately. It works once and expires on $expires.';
  }

  @override
  String get staffLinkSemantics => 'One-time setup link';

  @override
  String get staffLinkCopy => 'Copy link';

  @override
  String get staffLinkCopied => 'Link copied';

  @override
  String get staffLinkDone => 'Done';

  @override
  String get staffLinkOnceTitle => 'Shown once';

  @override
  String get staffLinkOnceMessage =>
      'Once you close this window the link cannot be shown again. A new one can be issued.';

  @override
  String userDocumentTitle(String id) {
    return 'User $id';
  }
}
