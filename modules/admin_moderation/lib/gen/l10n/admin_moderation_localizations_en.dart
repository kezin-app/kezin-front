// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_moderation_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminModerationLocalizationsEn extends AdminModerationLocalizations {
  AdminModerationLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get queueTitle => 'Moderation queue';

  @override
  String get moderationScreensLabel => 'Moderation screens';

  @override
  String get moderationLinkQueue => 'Queue';

  @override
  String get queueTableLabel => 'Moderation queue';

  @override
  String get queueRefresh => 'Refresh';

  @override
  String get queueFilters => 'Filters';

  @override
  String queueFiltersWithCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get queueFiltersSubtitle => 'Narrow the queue';

  @override
  String get queueFiltersReset => 'Reset';

  @override
  String get queueFiltersApply => 'Apply';

  @override
  String get queueFilterAll => 'All';

  @override
  String get queueFilterItemKind => 'Item';

  @override
  String get queueFilterCaseKind => 'Case kind';

  @override
  String get queueFilterSeverity => 'Severity';

  @override
  String get queueFilterStatus => 'Status';

  @override
  String get queueFilterAssignee => 'Assignee';

  @override
  String get queueFilterAssigneeAnyone => 'Anyone';

  @override
  String get queueFilterAssigneeMe => 'Assigned to me';

  @override
  String get queueFilterAssigneeUnassigned => 'Unassigned';

  @override
  String get queueFilterOverdueOnly => 'Overdue only';

  @override
  String get queueColumnCase => 'Case';

  @override
  String get queueColumnKindCategory => 'Kind and category';

  @override
  String get queueColumnTarget => 'Target';

  @override
  String queueReportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '$count report',
    );
    return '$_temp0';
  }

  @override
  String get queueColumnSeverity => 'Severity';

  @override
  String get queueColumnStatus => 'Status';

  @override
  String get queueColumnStatusAssignee => 'Status and assignee';

  @override
  String get queueColumnLegalDeadline => 'Legal deadline';

  @override
  String get queueColumnTargetDeadline => 'Target deadline';

  @override
  String get queueEmptyValue => '-';

  @override
  String get queueNoCaseNumber => 'No case number';

  @override
  String get queueUnassigned => 'Unassigned';

  @override
  String get queueNoCategory => 'No category';

  @override
  String get queueNoSeverity => 'Not set';

  @override
  String get queueItemCase => 'Case';

  @override
  String get queueItemCaseGroup => 'Case group';

  @override
  String get queueItemInvitationFile => 'Invitation file';

  @override
  String get queueKindReport => 'Report';

  @override
  String get queueKindAppeal => 'Appeal';

  @override
  String get queueKindGuestComplaint => 'Guest complaint';

  @override
  String get queueKindEventReview => 'Event review';

  @override
  String get queueKindStaffReport => 'Staff report';

  @override
  String get queueTargetEvent => 'Event';

  @override
  String get queueTargetUser => 'User';

  @override
  String get queueTargetAvatar => 'Avatar';

  @override
  String get queueTargetCoverPhoto => 'Cover photo';

  @override
  String get queueTargetMessage => 'Message';

  @override
  String get queueTargetInvitation => 'Invitation';

  @override
  String get queueTargetPlatform => 'Platform';

  @override
  String get queueTargetPhoto => 'Photo';

  @override
  String get queueStatusReceived => 'Received';

  @override
  String get queueStatusTriaged => 'Triaged';

  @override
  String get queueStatusDecided => 'Decided';

  @override
  String get queueStatusAnswered => 'Answered';

  @override
  String get queueStatusAppealed => 'Appealed';

  @override
  String get queueStatusClosed => 'Closed';

  @override
  String get queueDeadlineOverdue => 'Overdue';

  @override
  String get queueDeadlineAlerted => '80 % of the time used';

  @override
  String queueDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in $count day',
    );
    return '$_temp0';
  }

  @override
  String queueDueInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count hours',
      one: 'in $count hour',
    );
    return '$_temp0';
  }

  @override
  String queueDueInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count minutes',
      one: 'in $count minute',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days overdue',
      one: '$count day overdue',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours overdue',
      one: '$count hour overdue',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes overdue',
      one: '$count minute overdue',
    );
    return '$_temp0';
  }

  @override
  String get queueEmptyTitle => 'The queue is empty';

  @override
  String get queueEmptyDescription =>
      'No open cases match. New reports appear here.';

  @override
  String get queueEmptyFilteredDescription => 'No items match these filters.';

  @override
  String get queueErrorTitle => 'Could not load the queue';

  @override
  String get queueErrorDescription => 'Something went wrong. Try again.';

  @override
  String get queueOfflineTitle => 'No connection';

  @override
  String get queueOfflineDescription =>
      'Check your internet connection and try again.';

  @override
  String get queueRetry => 'Try again';

  @override
  String queuePagination(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get queueOpenUnavailable => 'Opening a case is not available yet.';

  @override
  String get queueCategoryR1 => 'R1 · Threat or dangerous behavior';

  @override
  String get queueCategoryR2 => 'R2 · Suspected minor';

  @override
  String get queueCategoryR3 => 'R3 · Sexual content or solicitation';

  @override
  String get queueCategoryR4 => 'R4 · Fraud, undisclosed money, phishing';

  @override
  String get queueCategoryR5 => 'R5 · Illegal content';

  @override
  String get queueCategoryR6 => 'R6 · Harassment or stalking';

  @override
  String get queueCategoryR7 => 'R7 · Discrimination';

  @override
  String get queueCategoryR8 => 'R8 · Restricted advertising';

  @override
  String get queueCategoryR9 =>
      'R9 · Organizer no-show or event differs from its card';

  @override
  String get queueCategoryR10 => 'R10 · Participant no-show pattern';

  @override
  String get queueCategoryR11 => 'R11 · Spam';

  @override
  String get queueCategoryR12 => 'R12 · Impersonation';

  @override
  String get queueCategoryR13 => 'R13 · My image without consent';

  @override
  String get queueCategoryR14 => 'R14 · Political assembly';

  @override
  String get queueCategoryR15 => 'R15 · Platform action';

  @override
  String get queueCategoryR16 => 'R16 · Other';

  @override
  String get queueCategoryR17 => 'R17 · Sexual-purpose or dating event';

  @override
  String get caseBack => 'Back to the queue';

  @override
  String caseTitle(String number) {
    return 'Case $number';
  }

  @override
  String get caseRefresh => 'Refresh';

  @override
  String get caseRetry => 'Retry';

  @override
  String get caseLoading => 'Loading the case';

  @override
  String get caseErrorTitle => 'The case did not load';

  @override
  String get caseErrorDescription => 'Try again in a moment.';

  @override
  String get caseOfflineTitle => 'No connection';

  @override
  String get caseOfflineDescription => 'Check your connection and try again.';

  @override
  String get caseNotFoundTitle => 'Case not found';

  @override
  String get caseNotFoundDescription =>
      'It may have been removed or the link is wrong.';

  @override
  String get caseAssignToMe => 'Assign to me';

  @override
  String get caseChangeAssignee => 'Change assignee';

  @override
  String caseAssignTo(String name) {
    return 'Assign to $name';
  }

  @override
  String get caseUnassign => 'Unassign';

  @override
  String caseAssignedTo(String name) {
    return 'Assigned to $name.';
  }

  @override
  String get caseUnassigned => 'The case is now unassigned.';

  @override
  String get caseAssignErrorClosed =>
      'The case is closed and cannot be reassigned.';

  @override
  String get caseAssignErrorInvalid =>
      'That person cannot be assigned to cases.';

  @override
  String get caseAssignErrorForbidden => 'Your role cannot assign cases.';

  @override
  String get caseAssignError => 'The assignment did not go through. Try again.';

  @override
  String get caseSectionOverview => 'Case';

  @override
  String get caseFactKind => 'Kind';

  @override
  String get caseFactSource => 'Source';

  @override
  String get caseFactStatus => 'Status';

  @override
  String get caseFactSeverity => 'Severity';

  @override
  String get caseFactSuggestedSeverity => 'Suggested severity';

  @override
  String get caseFactCategory => 'Category';

  @override
  String get caseFactAssignee => 'Assignee';

  @override
  String get caseFactReceived => 'Received';

  @override
  String get caseFactLegalDeadline => 'Legal deadline';

  @override
  String get caseFactTargetDeadline => 'Target deadline';

  @override
  String get caseFactTriageDeadline => 'Triage deadline';

  @override
  String get caseFactReviewDue => 'Review due';

  @override
  String get caseFactOutcome => 'Outcome';

  @override
  String get caseFactBadFaith => 'Bad-faith report';

  @override
  String get caseFactGroup => 'Case group';

  @override
  String get caseYes => 'Yes';

  @override
  String get caseNo => 'No';

  @override
  String get caseNone => '-';

  @override
  String get caseSourceApp => 'App';

  @override
  String get caseSourceWebForm => 'Web form (guest)';

  @override
  String get caseSourceStaff => 'Registered by staff';

  @override
  String get caseSourceSystem => 'System';

  @override
  String get caseOutcomeActionTaken => 'Action taken';

  @override
  String get caseOutcomeNoViolation => 'No violation found';

  @override
  String caseDeadlineOverdue(String relative) {
    return 'Overdue: $relative';
  }

  @override
  String caseDeadlineAlerted(String relative) {
    return '80 % of the time used: $relative';
  }

  @override
  String caseDeadlineValue(String relative, String absolute) {
    return '$relative, $absolute';
  }

  @override
  String caseGroupValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cases from the same target',
      one: '$count case from the same target',
    );
    return '$_temp0';
  }

  @override
  String caseInvitationFileValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports on the sender',
      one: '$count report on the sender',
    );
    return '$_temp0';
  }

  @override
  String get caseOpenGroup => 'Open the case group';

  @override
  String get caseOpenInvitationFile => 'Open the invitation file';

  @override
  String get caseSectionReport => 'Report';

  @override
  String get caseNoDescription => 'No text: a one-tap report.';

  @override
  String get caseFactReporter => 'Reporter';

  @override
  String get caseReporterGuest => 'Guest (no account)';

  @override
  String get caseFactReporterEmail => 'Reporter e-mail';

  @override
  String get caseFactHappenedOffline => 'Happened offline';

  @override
  String get caseFactOfflineDate => 'Offline date';

  @override
  String get caseFactContactAllowed => 'Contact allowed';

  @override
  String get caseFactDepicted => 'Reporter is the depicted person';

  @override
  String get caseSectionEvidence => 'Evidence';

  @override
  String get caseNoEvidence => 'No evidence images.';

  @override
  String get caseEvidenceViewer => 'Evidence of the report';

  @override
  String get caseSectionTarget => 'Target as it was reported';

  @override
  String get caseFactTargetType => 'Type';

  @override
  String get caseFactTargetTitle => 'Title';

  @override
  String get caseFactTargetOwner => 'Owner';

  @override
  String get caseFactCaptured => 'Captured';

  @override
  String get caseTargetRemoved =>
      'The content has been removed. This is the snapshot taken when it was reported.';

  @override
  String get caseNoSnapshot => 'No snapshot of the target was kept.';

  @override
  String get caseSnapshotNoDetails => 'The snapshot has no further details.';

  @override
  String get caseFactDescription => 'Description';

  @override
  String get caseFactStartsAt => 'Starts';

  @override
  String get caseFactPlace => 'Place';

  @override
  String get caseFactAbout => 'About';

  @override
  String get caseFactInvitationText => 'Invitation text';

  @override
  String get caseFactSender => 'Sender';

  @override
  String get caseFactEvent => 'Event';

  @override
  String get caseFactMessage => 'Reported message';

  @override
  String get caseSnapshotHistory => 'Change history';

  @override
  String get caseSnapshotMessages => 'Messages around it';

  @override
  String get caseSnapshotMessageReported => 'reported';

  @override
  String caseSnapshotMessageLine(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String get caseSnapshotPhotos => 'Photos in the snapshot';

  @override
  String get caseSnapshotViewer => 'Snapshot photos';

  @override
  String get caseOpenProfile => 'Open the owner\'s profile';

  @override
  String get caseOpenEvent => 'Open the event card';

  @override
  String get caseSectionReporterCases => 'Earlier cases of the reporter';

  @override
  String get caseSectionOwnerCases => 'Earlier cases about the target\'s owner';

  @override
  String get caseHistoryFiled => 'Reports filed';

  @override
  String get caseHistoryBadFaith => 'Filed in bad faith';

  @override
  String get caseHistoryAgainst => 'Cases against';

  @override
  String get caseHistoryActions => 'Actions in the last 12 months';

  @override
  String get caseListColumnReporter => 'Reporter';

  @override
  String get caseListEmptyTitle => 'No other cases';

  @override
  String get caseListEmptyDescription => 'Nothing earlier is on record.';

  @override
  String get caseListErrorTitle => 'The list did not load';

  @override
  String get caseListErrorDescription => 'Try again in a moment.';

  @override
  String get caseListTableLabelReporter => 'Earlier cases of the reporter';

  @override
  String get caseListTableLabelOwner =>
      'Earlier cases about the target\'s owner';

  @override
  String get caseSectionActions => 'Earlier actions';

  @override
  String get caseNoActions => 'No actions on this case yet.';

  @override
  String get caseActionsLabel => 'Actions on the case';

  @override
  String caseActionLine(String type, String status) {
    return '$type ($status)';
  }

  @override
  String caseActionLineInterim(String type, String status) {
    return '$type, interim ($status)';
  }

  @override
  String caseActionDetail(String rule, String reason) {
    return '$rule: $reason';
  }

  @override
  String get caseActionApproveEvent => 'Event approved';

  @override
  String get caseActionDeclineEvent => 'Event declined';

  @override
  String get caseActionHideContent => 'Content hidden';

  @override
  String get caseActionRemoveContent => 'Content removed';

  @override
  String get caseActionHideProfilePhoto => 'Profile photo hidden';

  @override
  String get caseActionUnpublishEvent => 'Event unpublished';

  @override
  String get caseActionCancelEvent => 'Event cancelled';

  @override
  String get caseActionWarn => 'Warning';

  @override
  String get caseActionRestrict => 'Restriction';

  @override
  String get caseActionSuspend => 'Suspension';

  @override
  String get caseActionBan => 'Ban';

  @override
  String get caseActionRestore => 'Restored';

  @override
  String get caseActionLiftAutomatedDecision => 'Automated decision lifted';

  @override
  String get caseActionStatusScheduled => 'scheduled';

  @override
  String get caseActionStatusActive => 'active';

  @override
  String get caseActionStatusEnded => 'ended';

  @override
  String get caseActionStatusReverted => 'reverted';

  @override
  String get caseSectionReply => 'Reply to the reporter';

  @override
  String get caseNoReply => 'No reply has been sent yet.';

  @override
  String caseReplySent(String time, String name) {
    return 'Sent $time by $name';
  }

  @override
  String caseReplyAppealUntil(String time) {
    return 'Can be appealed until $time';
  }

  @override
  String get caseSectionTimeline => 'Timeline';

  @override
  String get caseTimelineLabel => 'Case timeline';

  @override
  String get caseNoTimeline => 'No steps yet.';

  @override
  String get caseTimelineSystem => 'System';

  @override
  String get caseGroupTitle => 'Case group';

  @override
  String get caseGroupTableLabel => 'Cases of the group';

  @override
  String get caseGroupNote => 'Every reporter of this group gets a reply.';

  @override
  String get caseGroupEmptyTitle => 'No cases in this group';

  @override
  String get caseGroupEmptyDescription => 'The group has no member cases.';

  @override
  String caseGroupPagination(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get caseSectionTriage => 'Triage';

  @override
  String get caseTriageIntro =>
      'Set the severity of this case. The server recomputes the target deadline; the legal deadline does not change.';

  @override
  String caseTriageSuggested(String severity) {
    return 'Suggested severity: $severity';
  }

  @override
  String caseTriageRepetition(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions of the same level in the last 12 months.',
      one: '$count action of the same level in the last 12 months.',
      zero: 'No actions of the same level in the last 12 months.',
    );
    return '$_temp0';
  }

  @override
  String get caseTriageRule =>
      'Two actions of the same level within 12 months raise the next case one level.';

  @override
  String severitySpoken(int level) {
    return 'Severity level $level';
  }

  @override
  String get caseTriageGroupLabel => 'Severity';

  @override
  String get caseTriageS1 => 'Interim measure at once';

  @override
  String get caseTriageS2 => 'Content removed or suspension for 7 to 30 days';

  @override
  String get caseTriageS3 => 'Warning or correction';

  @override
  String get caseTriageS4 => 'Automated restriction';

  @override
  String get caseTriageNoteLabel => 'Note (optional)';

  @override
  String get caseTriageNoteHelper => 'Visible to staff only.';

  @override
  String get caseSeverityNotSet => 'Not set at triage';

  @override
  String get caseActionNoticeTriageTitle => 'Set the severity first';

  @override
  String get caseActionNoticeTriage =>
      'A permanent ban needs a severity set at triage. The category default is only a suggestion. Close this dialog, set the severity in the triage section of the case, then apply the ban.';

  @override
  String get caseActionErrorTriageRequired =>
      'The ban was not applied: the severity of this case is not set at triage. Close this dialog and set it in the triage section.';

  @override
  String get caseTriageSubmit => 'Set severity';

  @override
  String caseTriageSaved(String severity) {
    return 'Severity set to $severity.';
  }

  @override
  String get caseTriageErrorClosed =>
      'The case is closed and cannot be triaged.';

  @override
  String get caseTriageErrorForbidden => 'Your role cannot triage cases.';

  @override
  String get caseTriageErrorNotFound => 'Case not found.';

  @override
  String get caseTriageError => 'The severity was not saved. Try again.';

  @override
  String get caseInterimBannerTitle => 'Interim measure pending';

  @override
  String get caseInterimBannerMessage =>
      'This S1 case needs an interim measure: hide the content or suspend pending review. It stays flagged until one is applied.';

  @override
  String get caseInterimDialogTitle => 'Interim measure required';

  @override
  String get caseInterimDialogDescription =>
      'An S1 case needs an interim measure at once: hide the content or suspend pending review. If you apply it later, the case stays flagged until it is applied.';

  @override
  String get caseInterimDialogLater => 'Apply later';

  @override
  String get caseActionApplyButton => 'Apply action';

  @override
  String get caseActionDialogTitle => 'Apply action';

  @override
  String get caseActionDialogDescription =>
      'The user is told the rule, the facts and how to appeal. The action is logged and cannot be edited or deleted.';

  @override
  String get caseActionInterimDialogTitle => 'Apply interim measure';

  @override
  String get caseActionInterimDialogDescription =>
      'Hide the content or suspend the account pending review. The action is logged as an interim measure.';

  @override
  String get caseActionRestoreDialogTitle => 'Restore';

  @override
  String caseActionRestoreDialogDescription(String action) {
    return 'Reverts the earlier action: $action.';
  }

  @override
  String get caseActionSubmit => 'Apply';

  @override
  String get caseActionRestoreSubmit => 'Restore';

  @override
  String get caseActionCancel => 'Cancel';

  @override
  String get caseActionTypeLabel => 'Action';

  @override
  String get caseActionTypePlaceholder => 'Choose an action';

  @override
  String get caseActionChoiceApproveEvent => 'Approve the event';

  @override
  String get caseActionChoiceDeclineEvent => 'Decline the event';

  @override
  String get caseActionChoiceHideContent => 'Hide content';

  @override
  String get caseActionChoiceRemoveContent => 'Remove content';

  @override
  String get caseActionChoiceHideProfilePhoto => 'Hide profile photo';

  @override
  String get caseActionChoiceUnpublishEvent => 'Unpublish the event';

  @override
  String get caseActionChoiceCancelEvent => 'Cancel the event';

  @override
  String get caseActionChoiceWarn => 'Warn the user';

  @override
  String get caseActionChoiceRestrict => 'Restrict the user';

  @override
  String get caseActionChoiceSuspend => 'Suspend the account';

  @override
  String get caseActionChoiceBan => 'Ban permanently';

  @override
  String get caseActionChoiceRestore => 'Restore';

  @override
  String get caseActionChoiceLiftAutomatedDecision =>
      'Lift an automated decision';

  @override
  String get caseActionRuleLabel => 'Rule';

  @override
  String get caseActionRulePlaceholder => 'Choose a rule';

  @override
  String get caseActionRuleLabelOptional => 'Rule (optional)';

  @override
  String get caseActionRuleHelper => 'Cited to the user.';

  @override
  String get caseActionReasonLabel => 'Reason';

  @override
  String get caseActionReasonLabelOptional => 'Reason (optional)';

  @override
  String get caseActionReasonHelper =>
      'The facts relied on. The user sees them.';

  @override
  String get caseActionRestrictionLabel => 'Restriction';

  @override
  String get caseActionRestrictionNoPublicEvents => 'No Public Event creation';

  @override
  String get caseActionRestrictionApprovalOnly => 'Approval-only joining';

  @override
  String get caseActionRestrictionInvitationCooldown => 'Invitation cooldown';

  @override
  String get caseActionDurationLabel => 'Duration, days';

  @override
  String caseActionDurationHelper(int min, int max) {
    return '$min to $max days.';
  }

  @override
  String get caseActionEvidenceLabel => 'Evidence reference (optional)';

  @override
  String get caseActionEvidenceHelper => 'A screenshot, a document or a link.';

  @override
  String get caseActionAuthorityLabel => 'Authority order reference (optional)';

  @override
  String get caseActionAuthorityHelper =>
      'Fill in when content is removed on an order of an authority. Note the deadline of the order in the reason.';

  @override
  String get caseActionFollowUpLabel => 'Also suspend the owner (P19)';

  @override
  String get caseActionFollowUpDurationLabel => 'Suspension, days';

  @override
  String get caseActionNoticeBanTitle => 'Permanent ban';

  @override
  String get caseActionNoticeBanCooling =>
      'On a case that is not S1 the ban takes effect after a 24-hour cooling period. Until then it shows as scheduled.';

  @override
  String get caseActionNoticeBanImmediate =>
      'On an S1 case the ban takes effect at once.';

  @override
  String get caseActionNoticeSuspendTitle => 'Suspension';

  @override
  String get caseActionNoticeSuspend =>
      'Future Published events of the user are unpublished, participants are notified and chats are frozen. The account can only use the restricted session.';

  @override
  String get caseActionErrorRule => 'Choose the rule the action cites.';

  @override
  String get caseActionErrorReason => 'Write the reason.';

  @override
  String get caseActionErrorRestriction => 'Choose the restriction.';

  @override
  String caseActionErrorDuration(int min, int max) {
    return 'Enter $min to $max days.';
  }

  @override
  String get caseActionErrorTitle => 'The action was not applied';

  @override
  String get caseActionError => 'Try again.';

  @override
  String get caseActionErrorForbidden => 'Your role cannot apply actions.';

  @override
  String get caseActionErrorClosed => 'The case is closed.';

  @override
  String get caseActionErrorNotRevertible => 'This action cannot be restored.';

  @override
  String get caseActionErrorAlreadyReverted =>
      'This action was already restored.';

  @override
  String get caseActionErrorTargetNotFound =>
      'The target was not found. It may have been removed.';

  @override
  String get caseActionErrorTargetMismatch =>
      'This action does not fit the target.';

  @override
  String get caseActionErrorConflict =>
      'The event changed meanwhile. The case was reloaded. Review it and apply the action again.';

  @override
  String get caseActionErrorNotFound => 'Case not found.';

  @override
  String caseActionApplied(String action) {
    return 'Applied: $action.';
  }

  @override
  String caseActionFollowUpFailed(String reason) {
    return 'The first action was applied, but the suspension was not. $reason';
  }

  @override
  String caseActionFromTo(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String caseActionScheduledFor(String date) {
    return 'Takes effect $date';
  }

  @override
  String caseActionEvidence(String ref) {
    return 'Evidence: $ref';
  }

  @override
  String caseActionAuthorityOrder(String ref) {
    return 'Authority order: $ref';
  }

  @override
  String caseActionRejected(String date) {
    return 'Not applied: the target changed ($date)';
  }

  @override
  String caseActionRestriction(String kind) {
    return 'Restriction: $kind';
  }

  @override
  String get caseActionRestoreButton => 'Restore';

  @override
  String caseActionRestoreSemantics(String action) {
    return 'Restore: $action';
  }

  @override
  String get caseInterimDialogApply => 'Apply interim measure';

  @override
  String get caseInterimBannerAction => 'Apply interim measure';

  @override
  String get moderationRuleP1 => 'Violence, terrorism, extremism';

  @override
  String get moderationRuleP2 => 'Incitement of hatred';

  @override
  String get moderationRuleP3 => 'Separatism';

  @override
  String get moderationRuleP4 => 'Promotion of suicide and drugs';

  @override
  String get moderationRuleP5 => 'Pornography and sexual solicitation';

  @override
  String get moderationRuleP6 => 'Fraud and deception';

  @override
  String get moderationRuleP7 => 'Knowingly false information';

  @override
  String get moderationRuleP8 => 'Protected secrets';

  @override
  String get moderationRuleP9 => 'Restricted advertising';

  @override
  String get moderationRuleP10 => 'Undisclosed payment';

  @override
  String get moderationRuleP11 => 'Political assemblies';

  @override
  String get moderationRuleP12 => 'Harassment, threats, doxxing';

  @override
  String get moderationRuleP13 => 'Discrimination';

  @override
  String get moderationRuleP14 => 'Weapons and unsafe activities';

  @override
  String get moderationRuleP15 => 'Spam';

  @override
  String get moderationRuleP16 => 'Impersonation';

  @override
  String get moderationRuleP17 => 'Circumventing enforcement';

  @override
  String get moderationRuleP18 => 'Minors';

  @override
  String get moderationRuleP19 => 'Sexual-purpose or dating event';

  @override
  String get moderationRuleR1 => 'Threat or dangerous behavior';

  @override
  String get moderationRuleR2 => 'Suspected minor';

  @override
  String get moderationRuleR3 => 'Sexual content or solicitation';

  @override
  String get moderationRuleR4 => 'Fraud, undisclosed money, phishing';

  @override
  String get moderationRuleR5 => 'Illegal content';

  @override
  String get moderationRuleR6 => 'Harassment or stalking';

  @override
  String get moderationRuleR7 => 'Discrimination';

  @override
  String get moderationRuleR8 => 'Restricted advertising';

  @override
  String get moderationRuleR9 =>
      'Organizer no-show or event differs from the card';

  @override
  String get moderationRuleR10 => 'Participant no-show pattern';

  @override
  String get moderationRuleR11 => 'Spam';

  @override
  String get moderationRuleR12 => 'Impersonation';

  @override
  String get moderationRuleR13 => 'My image without consent';

  @override
  String get moderationRuleR14 => 'Political assembly';

  @override
  String get moderationRuleR15 => 'Platform action';

  @override
  String get moderationRuleR16 => 'Other';

  @override
  String get moderationRuleR17 => 'Sexual-purpose or dating event';

  @override
  String get caseReplyIntro =>
      'Choose the outcome and a template, then edit the text in the reporter\'s language before you send it.';

  @override
  String get caseReplyOutcomeGroup => 'Outcome of the report';

  @override
  String get caseReplyOutcomeActionTakenHint => 'Needs an action on this case.';

  @override
  String get caseReplyOutcomeNoViolationHint =>
      'The reporter is told that no violation was found.';

  @override
  String get caseReplyTemplateLabel => 'Template';

  @override
  String get caseReplyTemplatePlaceholder => 'Choose a template';

  @override
  String get caseReplyTemplatesLoading => 'Loading templates';

  @override
  String get caseReplyTemplatesError =>
      'The reply templates could not be loaded.';

  @override
  String get caseReplyTemplatesRetry => 'Try again';

  @override
  String get caseReplyTextLabel => 'Reply text';

  @override
  String get caseReplyTextHelper =>
      'The reporter sees this text in the app. Edit it in the reporter\'s language.';

  @override
  String get caseReplyErrorPlaceholder =>
      'Fill in the parts in curly braces before you send the reply.';

  @override
  String caseReplyErrorTooLong(int max) {
    return 'The reply is longer than $max characters.';
  }

  @override
  String get caseReplyGroupLabel => 'Send to every reporter of this target';

  @override
  String caseReplyGroupHelper(int count) {
    return '$count reports are in this group. Each reporter gets the reply and it is logged on each case.';
  }

  @override
  String get caseReplyBadFaithLabel => 'Mark as bad-faith report';

  @override
  String get caseReplyBadFaithHelper =>
      'Repeated unfounded reports against the same user count as a violation by the reporter.';

  @override
  String caseReplyEmailNote(String email) {
    return 'This is a guest complaint. The reply is sent by e-mail to $email.';
  }

  @override
  String get caseReplyEmailNoteNoAddress =>
      'This is a guest complaint. The reply is sent by e-mail.';

  @override
  String get caseReplyReportedUserNote =>
      'The reported user hears of a measure only through the notification of the action, not through this reply.';

  @override
  String get caseReplySubmit => 'Send reply';

  @override
  String get caseReplyErrorTitle => 'The reply was not sent';

  @override
  String get caseReplyErrorForbidden =>
      'Your role does not allow sending replies.';

  @override
  String get caseReplyErrorNotAllowed =>
      'This case cannot be answered now. It was reloaded.';

  @override
  String get caseReplyErrorActionRequired =>
      '\"Action taken\" needs at least one action on this case. Apply an action first, or choose \"No violation found\".';

  @override
  String get caseReplyErrorTemplate =>
      'The template was not found. Choose another one.';

  @override
  String get caseReplyErrorClosed => 'The case is closed.';

  @override
  String get caseReplyErrorInvalid =>
      'The reply is not valid. Check the template and the text.';

  @override
  String get caseReplyError => 'The reply could not be sent. Try again.';

  @override
  String get caseReplySentSnackbar =>
      'Reply sent. The reporter sees the status in the app.';

  @override
  String get caseReplySentSnackbarGuest => 'Reply sent by e-mail.';

  @override
  String get caseReplySentSnackbarGroup =>
      'Reply sent to every reporter of this target.';

  @override
  String get caseReplyVisibleInApp =>
      'The reporter sees this status and reply in the app.';

  @override
  String caseReplySentByEmail(String email) {
    return 'The reply was sent by e-mail to $email.';
  }

  @override
  String get caseReplySentByEmailNoAddress => 'The reply was sent by e-mail.';

  @override
  String get caseEventReviewTitle => 'Pre-publication review';

  @override
  String get caseEventReviewPostTitle => 'Post-publication review';

  @override
  String get caseEventReviewLoading => 'Loading the event review';

  @override
  String get caseEventReviewErrorTitle =>
      'The event review could not be loaded';

  @override
  String get caseEventReviewErrorDescription =>
      'The reasons and deadlines of the event are not shown. Try again.';

  @override
  String get caseEventReviewForbidden =>
      'The event review is not available for your role.';

  @override
  String get caseEventReviewFactState => 'Event state';

  @override
  String get caseEventReviewFactReasons => 'Review reasons';

  @override
  String get caseEventReviewFactRequested => 'Sent to review';

  @override
  String get caseEventReviewFactTarget => 'Target decision time';

  @override
  String get caseEventReviewFactMaximum => 'Maximum decision time';

  @override
  String get caseEventStateDraft => 'Draft';

  @override
  String get caseEventStateUnderReview => 'Under review';

  @override
  String get caseEventStatePublished => 'Published';

  @override
  String get caseEventStateHidden => 'Hidden';

  @override
  String get caseEventStateCancelled => 'Cancelled';

  @override
  String get caseEventStateCompleted => 'Completed';

  @override
  String get caseEventReasonPilot => 'Pilot review of a Public Event';

  @override
  String get caseEventReasonTwoPerson => 'Two-person Public Event';

  @override
  String get caseEventReasonGenderRestricted => 'Gender restriction';

  @override
  String get caseEventReasonStopWordAmbiguous => 'Ambiguous stop-word match';

  @override
  String get caseEventReasonStopWordAutoHidden =>
      'Hidden after a stop-word match';

  @override
  String get caseEventReviewAlwaysTitle => 'Always reviewed';

  @override
  String get caseEventReviewAlwaysMessage =>
      'Two-person Public Events, events with a gender restriction and ambiguous stop-word matches stay in review after 24 hours, also for experienced Organizers.';

  @override
  String get caseEventReviewFlaggedTitle =>
      'Auto-approved, flagged for post-publication review';

  @override
  String get caseEventReviewFlaggedMessage =>
      'The event was not decided in time and is published. Keep it published to close this review, or apply an action in the Earlier actions section.';

  @override
  String get caseEventReviewPublishedTitle => 'Published meanwhile';

  @override
  String get caseEventReviewPublishedMessage =>
      'The event no longer waits for a decision. Review it after publication: apply an action in the Earlier actions section.';

  @override
  String get caseEventReviewApprove => 'Approve event';

  @override
  String get caseEventReviewDecline => 'Decline event';

  @override
  String get caseEventReviewKeep => 'Keep published';

  @override
  String get caseEventReviewApproveTitle => 'Approve the event';

  @override
  String get caseEventReviewApproveDescription =>
      'The event is published and the Organizer is notified. A rule and a reason are optional.';

  @override
  String get caseEventReviewApproveSubmit => 'Approve event';

  @override
  String get caseEventReviewDeclineTitle => 'Decline the event';

  @override
  String get caseEventReviewDeclineDescription =>
      'The event returns to draft and the Organizer is notified. A rule and a reason are required.';

  @override
  String get caseEventReviewDeclineSubmit => 'Decline event';

  @override
  String get caseEventReviewKeepTitle => 'Close the post-publication review';

  @override
  String get caseEventReviewKeepDescription =>
      'The event stays published and no measure is applied. A rule and a reason are optional.';

  @override
  String get caseEventReviewKeepSubmit => 'Keep published';

  @override
  String get caseAppealTitle => 'Appeal';

  @override
  String get caseAppealNoText => 'The user wrote no text with the appeal.';

  @override
  String get caseAppealFactSubject => 'Appealed decision';

  @override
  String get caseAppealFactDecidedBy => 'Decided by';

  @override
  String get caseAppealDecidedByNone => 'No staff member (automated)';

  @override
  String get caseAppealFactTarget => 'Target decision time';

  @override
  String get caseAppealFactMaximum => 'Maximum decision time';

  @override
  String get caseAppealFactOutcome => 'Appeal outcome';

  @override
  String get caseAppealSubjectCaseReply => 'Reply to a report';

  @override
  String get caseAppealSubjectModerationDecision => 'Moderation decision';

  @override
  String get caseAppealSubjectAutomatedDecision => 'Automated decision';

  @override
  String get caseAppealOutcomeUpheld => 'Upheld';

  @override
  String get caseAppealOutcomeRejected => 'Rejected';

  @override
  String get caseAppealOutcomeResolved => 'Resolved';

  @override
  String get caseAppealDecideButton => 'Decide appeal';

  @override
  String get caseAppealOpenOriginal => 'Open the original case';

  @override
  String get caseAppealDialogTitle => 'Decide the appeal';

  @override
  String get caseAppealDialogDescription =>
      'Upholding reverts the measure at once and the user is told. Rejecting keeps it. The reply is sent to the user.';

  @override
  String get caseAppealOutcomeGroup => 'Decision on the appeal';

  @override
  String get caseAppealOutcomeUpheldHint =>
      'The appealed measure is reverted at once.';

  @override
  String get caseAppealOutcomeRejectedHint =>
      'The appealed measure stays in place.';

  @override
  String get caseAppealReasonHelper =>
      'The facts you relied on. They are kept with the restore or the lift.';

  @override
  String get caseAppealReplyHelper =>
      'The user sees this text in the app. Edit it in the user\'s language.';

  @override
  String get caseAppealSubmit => 'Send decision';

  @override
  String get caseAppealErrorTemplateMissing => 'Choose a template.';

  @override
  String get caseAppealErrorTextMissing => 'Write the reply text.';

  @override
  String get caseAppealErrorTitle => 'The appeal was not decided';

  @override
  String get caseAppealErrorForbidden =>
      'Your role does not allow deciding appeals.';

  @override
  String caseAppealErrorPause(String time) {
    return 'This appeal is of your own decision. It can be decided from $time, so another moderator or a separate sitting reviews it.';
  }

  @override
  String get caseAppealErrorPauseNoTime =>
      'This appeal is of your own decision. It cannot be decided yet.';

  @override
  String get caseAppealErrorNotAnAppeal =>
      'This case is not an appeal that can be decided now. It was reloaded.';

  @override
  String get caseAppealErrorClosed =>
      'The appeal is already decided. The case was reloaded.';

  @override
  String get caseAppealError => 'The appeal could not be decided. Try again.';

  @override
  String get caseAppealDecidedUpheld =>
      'Appeal upheld. The measure was reverted and the user was answered.';

  @override
  String get caseAppealDecidedRejected =>
      'Appeal rejected. The user was answered.';

  @override
  String get caseAutomatedTitle => 'Automated decisions';

  @override
  String get caseAutomatedIntro =>
      'Measures the system applied to the user from counted reports and invitations. Lifting one takes effect at once.';

  @override
  String get caseAutomatedNoUser =>
      'The user of this case is not known, so no automated decisions are shown.';

  @override
  String get caseAutomatedLoading => 'Loading automated decisions';

  @override
  String get caseAutomatedErrorTitle =>
      'The automated decisions could not be loaded';

  @override
  String get caseAutomatedErrorDescription =>
      'The list is not shown. Try again.';

  @override
  String get caseAutomatedForbidden =>
      'Automated decisions are not available for your role.';

  @override
  String get caseAutomatedEmpty =>
      'The system applied no automated decision to this user.';

  @override
  String get caseAutomatedListLabel => 'Automated decisions of the user';

  @override
  String get caseAutomatedTypeApprovalOnlyJoining => 'Approval-only joining';

  @override
  String get caseAutomatedTypeInvitationCooldown => 'Invitation cooldown';

  @override
  String get caseAutomatedTypeEventAutoHide => 'Event hidden automatically';

  @override
  String caseAutomatedLine(String type, String status) {
    return '$type: $status';
  }

  @override
  String get caseAutomatedStatusApplied => 'in effect';

  @override
  String get caseAutomatedStatusLifted => 'lifted';

  @override
  String caseAutomatedMetricPercent(int value, int threshold) {
    return '$value % against a threshold of $threshold %';
  }

  @override
  String caseAutomatedMetricCount(int value, int threshold) {
    return '$value against a threshold of $threshold';
  }

  @override
  String caseAutomatedEnds(String time) {
    return 'Ends $time';
  }

  @override
  String caseAutomatedLiftedByAppeal(String time) {
    return 'Lifted $time after an upheld appeal';
  }

  @override
  String caseAutomatedLiftedByModerator(String time) {
    return 'Lifted $time by a moderator';
  }

  @override
  String get caseAutomatedLift => 'Lift';

  @override
  String caseAutomatedLiftSemantics(String type) {
    return 'Lift $type';
  }

  @override
  String get caseAutomatedLiftTitle => 'Lift the automated decision';

  @override
  String get caseAutomatedLiftDescription =>
      'The measure ends at once and the user is notified. A rule and a reason are required.';

  @override
  String get caseAutomatedLiftSubmit => 'Lift decision';

  @override
  String get caseAutomatedErrorAlreadyLifted =>
      'This automated decision was already lifted.';

  @override
  String get caseAutomatedErrorNotFound =>
      'The automated decision was not found.';

  @override
  String inviteFileHeading(String sender) {
    return 'Invitations of $sender';
  }

  @override
  String get inviteFileStatusOpen => 'Open';

  @override
  String get inviteFileStatusDecided => 'Decided';

  @override
  String get inviteFileStatusReplied => 'Reporters answered';

  @override
  String get inviteFileStatusClosed => 'Closed';

  @override
  String get inviteFileDecisionNoViolation => 'No violation';

  @override
  String get inviteFileDecisionWarning => 'Warning';

  @override
  String get inviteFileDecisionCooldown => 'Invitation cooldown';

  @override
  String get inviteFileSectionOverview => 'File';

  @override
  String get inviteFileFactSender => 'Sender';

  @override
  String get inviteFileFactOpened => 'Opened';

  @override
  String get inviteFileFactReports => 'Reports';

  @override
  String get inviteFileFactNearestDue => 'Nearest legal deadline';

  @override
  String get inviteFileFactDecision => 'Decision';

  @override
  String get inviteFileFactDecidedAt => 'Decided';

  @override
  String get inviteFileOpenProfile => 'Open sender profile';

  @override
  String get inviteFileSectionHistory => 'Invitation history of the sender';

  @override
  String get inviteFileFactSentTotal => 'Invitations sent';

  @override
  String get inviteFileFactSentMonth => 'Sent in the last 30 days';

  @override
  String get inviteFileFactReportedMonth => 'Reported in the last 30 days';

  @override
  String get inviteFileCooldownsLabel => 'Invitation cooldowns';

  @override
  String get inviteFileCooldownsEmpty => 'No earlier cooldowns.';

  @override
  String inviteFileCooldownLine(String source, String state) {
    return '$source cooldown ($state)';
  }

  @override
  String get inviteFileCooldownSourceAutomated => 'automatic';

  @override
  String get inviteFileCooldownSourceModerator => 'by a moderator';

  @override
  String get inviteFileCooldownActive => 'in effect';

  @override
  String get inviteFileCooldownEnded => 'ended';

  @override
  String inviteFileCooldownPeriod(String from, String until) {
    return 'From $from to $until';
  }

  @override
  String get inviteFileSectionRestrictions => 'Earlier restrictions';

  @override
  String get inviteFileRestrictionsLabel =>
      'Earlier restrictions of the sender';

  @override
  String get inviteFileRestrictionsEmpty => 'No earlier restrictions.';

  @override
  String get inviteFileSectionReports => 'Reports in this file';

  @override
  String get inviteFileReportsNote =>
      'One decision answers every reporter. The sender never sees who reported.';

  @override
  String get inviteFileReportsTableLabel => 'Reports of the invitation file';

  @override
  String get inviteFileReportsEmptyTitle => 'No reports in this file';

  @override
  String get inviteFileReportsEmptyDescription => 'The file has no reports.';

  @override
  String get inviteFileSectionDecision => 'Decision';

  @override
  String get inviteFileDecideButton => 'Decide file';

  @override
  String get inviteFileDecisionDecided =>
      'The file is decided. A new report opens a new file.';

  @override
  String get inviteFileDecisionReadOnly =>
      'Your role can read this file but not decide it.';

  @override
  String get inviteFileAutomatedTitle =>
      'The automatic cooldown is already in effect';

  @override
  String inviteFileAutomatedMessage(String until) {
    return 'The third report within 30 days started a cooldown until $until. \"Invitation cooldown\" confirms it without a second action, and reporters are told only \"Action taken\".';
  }

  @override
  String get inviteFileDialogTitle => 'Decide invitation file';

  @override
  String get inviteFileDialogDescription =>
      'One decision for every report in this file. Every reporter gets the reply, and the sender is not told who reported.';

  @override
  String get inviteFileDecisionGroup => 'Decision on the file';

  @override
  String get inviteFileHintNoViolation =>
      'Reporters are told that no violation was found. The sender is not notified.';

  @override
  String get inviteFileHintWarning =>
      'The sender gets a warning that names no reporter and no invitation.';

  @override
  String get inviteFileHintCooldown =>
      'The sender cannot send invitations for the chosen days.';

  @override
  String get inviteFileDaysLabel => 'Cooldown in days';

  @override
  String get inviteFileDaysHelper => 'From 7 to 30 days.';

  @override
  String get inviteFileErrorDays => 'Enter a whole number from 7 to 30.';

  @override
  String get inviteFileConfirmAutomated =>
      'The automatic cooldown stays as it is. No second action is written.';

  @override
  String get inviteFileReasonHelper =>
      'Facts for the notice to the sender. Name no reporter.';

  @override
  String get inviteFileTemplateHelper =>
      'Reporters get this reply. It says only \"Action taken\" or \"No violation found\".';

  @override
  String get inviteFileTemplatePreview => 'Reply to every reporter';

  @override
  String get inviteFileSubmit => 'Send decision';

  @override
  String get inviteFileErrorTemplate => 'Choose a template.';

  @override
  String get inviteFileErrorTitle => 'The file was not decided';

  @override
  String get inviteFileErrorForbidden =>
      'Your role does not allow deciding invitation files.';

  @override
  String get inviteFileErrorAlreadyDecided =>
      'This file was already decided. It has been reloaded.';

  @override
  String get inviteFileErrorDuration =>
      'The cooldown must last from 7 to 30 days.';

  @override
  String get inviteFileErrorNotFound => 'The invitation file was not found.';

  @override
  String get inviteFileError => 'The decision could not be sent. Try again.';

  @override
  String get inviteFileDecidedSnackbar =>
      'Invitation file decided. Every reporter was answered.';

  @override
  String get inviteFileNotFoundTitle => 'Invitation file not found';

  @override
  String get inviteFileNotFoundDescription =>
      'The file may have been removed. Go back to the queue.';

  @override
  String get caseActionSuspectedMinorLabel => 'Suspected minor';

  @override
  String get caseActionSuspectedMinorHelper =>
      'Starts a 7-day age check. The user\'s events are unpublished. Unless the user refutes it, the account is deleted and the phone number is flagged for 30 days.';

  @override
  String caseAgeCheckDue(String date) {
    return 'Age check until $date';
  }

  @override
  String get caseAgeCheckEffects =>
      'The user\'s events are unpublished while the check runs. A confirmed minor, or no decision in 7 days, deletes the account and flags the phone number for 30 days.';

  @override
  String get caseAgeCheckOutcomeRefuted =>
      'Age check: refuted. The account is restored.';

  @override
  String get caseAgeCheckOutcomeConfirmed =>
      'Age check: confirmed minor. The account is deleted and the phone number is flagged for 30 days.';

  @override
  String caseAgeCheckOutcomeExpired(String date) {
    return 'Age check: no decision by $date. The account is deleted and the phone number is flagged for 30 days.';
  }

  @override
  String get caseAgeCheckButton => 'Record age check';

  @override
  String caseAgeCheckSemantics(String action) {
    return 'Record the age check of: $action';
  }

  @override
  String get caseAgeCheckDialogTitle => 'Record the age check';

  @override
  String get caseAgeCheckDialogDescription =>
      'Refuted restores the account. Confirmed minor deletes it and flags the phone number for 30 days.';

  @override
  String get caseAgeCheckOutcomeLabel => 'Outcome';

  @override
  String get caseAgeCheckOutcomePlaceholder => 'Choose the outcome';

  @override
  String get caseAgeCheckRefuted => 'Refuted';

  @override
  String get caseAgeCheckConfirmedMinor => 'Confirmed minor';

  @override
  String get caseAgeCheckSubmit => 'Record outcome';

  @override
  String caseAgeCheckRecorded(String outcome) {
    return 'Age check recorded: $outcome.';
  }

  @override
  String get caseAgeCheckErrorTitle => 'The outcome was not recorded';

  @override
  String get caseAgeCheckError => 'Try again in a moment.';

  @override
  String get caseAgeCheckErrorForbidden =>
      'Your role cannot record an age check.';

  @override
  String get caseAgeCheckErrorNotPending =>
      'This age check was already decided or has ended. The case is reloaded.';

  @override
  String get caseAgeCheckErrorNotFound => 'This suspension was not found.';

  @override
  String get caseAgeCheckExpiredLabel => 'Expired';

  @override
  String get queueAgeReviews => 'Age reviews';

  @override
  String get ageReviewsTitle => 'Age reviews';

  @override
  String get ageReviewsTableLabel =>
      'Age reviews: retries to register with another date of birth';

  @override
  String get ageReviewsDescription =>
      'Retries to register with another date of birth while the identity is flagged. The dates are shown to staff only.';

  @override
  String get ageReviewsFilterAll => 'All';

  @override
  String get ageReviewStatusOpen => 'Open';

  @override
  String get ageReviewStatusRefused => 'Refusal kept';

  @override
  String get ageReviewStatusAllowed => 'Registration allowed';

  @override
  String get ageReviewsColumnAttempted => 'New date of birth';

  @override
  String get ageReviewsColumnFirst => 'First date of birth';

  @override
  String get ageReviewsColumnReceived => 'Received';

  @override
  String get ageReviewsColumnFlaggedUntil => 'Flagged until';

  @override
  String get ageReviewsColumnStatus => 'Status';

  @override
  String get ageReviewsColumnDecision => 'Decision';

  @override
  String get ageReviewsEmptyTitle => 'No age reviews';

  @override
  String get ageReviewsEmptyDescription =>
      'Nobody has retried to register with another date of birth.';

  @override
  String get ageReviewsEmptyFilteredDescription => 'No review has this status.';

  @override
  String get ageReviewsErrorTitle => 'Age reviews did not load';

  @override
  String get ageReviewsErrorDescription => 'Try again in a moment.';

  @override
  String get ageReviewsDateErased => 'Erased';

  @override
  String ageReviewDecidedBy(String name, String date, String note) {
    return '$name, $date: $note';
  }

  @override
  String get ageReviewKeepRefusal => 'Keep refusal';

  @override
  String get ageReviewAllowRegistration => 'Allow registration';

  @override
  String ageReviewKeepSemantics(String date) {
    return 'Keep the refusal for the attempt received $date';
  }

  @override
  String ageReviewAllowSemantics(String date) {
    return 'Allow registration for the attempt received $date';
  }

  @override
  String get ageReviewKeepTitle => 'Keep the refusal';

  @override
  String get ageReviewKeepDescription =>
      'The 30-day flag on the identity stays. The decision is saved with your note and cannot be changed.';

  @override
  String get ageReviewAllowTitle => 'Allow registration';

  @override
  String get ageReviewAllowDescription =>
      'The flag on the identity is lifted and the person may register again. The decision is saved with your note and cannot be changed.';

  @override
  String get ageReviewNoteLabel => 'Note';

  @override
  String get ageReviewNoteHelper =>
      'Why you decided this. 5 to 500 characters.';

  @override
  String get ageReviewNoteError => 'Write a note of 5 to 500 characters.';

  @override
  String get ageReviewErrorTitle => 'The decision was not saved';

  @override
  String get ageReviewError => 'Try again in a moment.';

  @override
  String get ageReviewErrorForbidden => 'Your role cannot decide age reviews.';

  @override
  String get ageReviewErrorAlreadyDecided =>
      'This review was already decided. The list is reloaded.';

  @override
  String get ageReviewErrorNotFound =>
      'This review was not found. The list is reloaded.';

  @override
  String get ageReviewDecidedKept => 'Refusal kept.';

  @override
  String get ageReviewDecidedAllowed => 'Registration allowed.';

  @override
  String get queueRegisterCase => 'Register a case';

  @override
  String get registerCaseTitle => 'Register a case';

  @override
  String get registerCaseDescription =>
      'Enter a complaint a guest sent by e-mail, or something you found yourself. The case enters the queue with its legal deadline.';

  @override
  String get registerCaseSubmit => 'Register';

  @override
  String get registerCaseConfirm => 'Confirm';

  @override
  String get registerCaseKindGroup => 'Kind of case';

  @override
  String get registerCaseKindGuest => 'E-mail complaint from a guest';

  @override
  String get registerCaseKindGuestHint =>
      'The 20-day deadline counts from the time the e-mail arrived.';

  @override
  String get registerCaseKindStaff => 'Found by staff';

  @override
  String get registerCaseKindStaffHint =>
      'For example a suspected minor. No reply goes to a reporter.';

  @override
  String get registerCaseStaffNote =>
      'The case is received now and has no reporter, so no reply is sent.';

  @override
  String get registerCaseEmailLabel => 'Guest\'s e-mail address';

  @override
  String get registerCaseEmailHelper => 'The address the complaint came from.';

  @override
  String get registerCaseErrorEmail => 'Enter a valid e-mail address.';

  @override
  String get registerCaseReceivedDateLabel => 'Date received';

  @override
  String get registerCaseReceivedTimeLabel => 'Time received';

  @override
  String get registerCaseReceivedHelper =>
      'When the e-mail arrived. Not in the future.';

  @override
  String get registerCaseErrorReceivedAt =>
      'The time received cannot be in the future.';

  @override
  String get registerCaseTargetTypeLabel => 'Target';

  @override
  String get registerCaseTargetIdLabel => 'Target ID';

  @override
  String get registerCaseTargetIdHelper =>
      'The identifier of the event, profile, photo, message or invitation.';

  @override
  String get registerCaseErrorTargetId =>
      'Enter the ID of the target (a UUID).';

  @override
  String get registerCaseErrorTargetNotFound => 'This target was not found.';

  @override
  String get registerCaseCategoryLabel => 'Category';

  @override
  String get registerCaseCategoryPlaceholder => 'Choose a category';

  @override
  String get registerCaseCategoryHelper =>
      'One of the report categories R1 to R17.';

  @override
  String get registerCaseErrorCategory => 'Choose a category.';

  @override
  String get registerCaseErrorCategoryNotAllowed =>
      'This category cannot be used for this case.';

  @override
  String get registerCaseDescriptionLabel => 'Description';

  @override
  String get registerCaseDescriptionHelper =>
      'What the guest wrote or what you found.';

  @override
  String registerCaseErrorDescription(int min, int max) {
    return 'Write $min to $max characters.';
  }

  @override
  String get registerCaseErrorTitle => 'The case was not registered';

  @override
  String get registerCaseError => 'Try again in a moment.';

  @override
  String get registerCaseErrorForbidden => 'Your role cannot register cases.';

  @override
  String get registerCaseErrorInvalid =>
      'Review the e-mail address, the time received and the description.';

  @override
  String registerCaseRegistered(String number, String due) {
    return 'Case $number registered. Legal deadline: $due.';
  }

  @override
  String get casePoliceSection => 'Police report';

  @override
  String get casePoliceLabel => 'Police reports of this case';

  @override
  String get casePoliceNone => 'No police report is recorded for this case.';

  @override
  String get casePoliceImmutable => 'Records cannot be edited or deleted.';

  @override
  String get casePoliceRecordButton => 'Record police report';

  @override
  String casePoliceEntry(String reference) {
    return 'Report $reference';
  }

  @override
  String casePoliceReportedAt(String time) {
    return 'Reported to the police $time';
  }

  @override
  String casePoliceNote(String note) {
    return 'Note: $note';
  }

  @override
  String get casePoliceDialogTitle => 'Record a police report';

  @override
  String get casePoliceDialogDescription =>
      'For a reliably known crime listed in Criminal Code art. 434: a prepared or committed grave crime against a minor\'s sexual inviolability, an especially grave crime or a prepared terrorist act. The report is made outside the admin panel without delay; record its reference and time here. The record cannot be edited or deleted.';

  @override
  String get casePoliceRefLabel => 'Report reference';

  @override
  String get casePoliceRefHelper =>
      'The number or reference the police gave. Up to 200 characters.';

  @override
  String get casePoliceErrorRef => 'Enter the reference, up to 200 characters.';

  @override
  String get casePoliceDateLabel => 'Date reported';

  @override
  String get casePoliceTimeLabel => 'Time reported';

  @override
  String get casePoliceConfirm => 'Confirm';

  @override
  String get casePoliceErrorReportedAt =>
      'The time reported cannot be in the future.';

  @override
  String get casePoliceNoteLabel => 'Note (optional)';

  @override
  String get casePoliceNoteHelper => 'Up to 1000 characters.';

  @override
  String get casePoliceErrorNote => 'The note is longer than 1000 characters.';

  @override
  String get casePoliceSubmit => 'Record report';

  @override
  String get casePoliceErrorTitle => 'The report was not recorded';

  @override
  String get casePoliceError => 'Try again in a moment.';

  @override
  String get casePoliceErrorForbidden =>
      'Your role cannot record police reports.';

  @override
  String get casePoliceErrorNotFound => 'This case was not found.';

  @override
  String get casePoliceErrorInvalid =>
      'Review the reference, the time reported and the note.';

  @override
  String get casePoliceRecorded => 'Police report recorded.';

  @override
  String get staffAlertsTitle => 'Alerts';

  @override
  String get staffAlertsTableLabel =>
      'Staff alerts: deadlines, user-count warning, incidents and emergency admin activity';

  @override
  String get staffAlertsDescription =>
      'Deadline alerts at 80 %, the user-count early warning, incident countdowns and emergency admin activity, newest first.';

  @override
  String get staffAlertsFilterAll => 'All';

  @override
  String staffAlertsFilterUnread(int count) {
    return 'Unread ($count)';
  }

  @override
  String get staffAlertsColumnType => 'Type';

  @override
  String get staffAlertsColumnAlert => 'Alert';

  @override
  String get staffAlertsColumnReceived => 'Received';

  @override
  String get staffAlertsColumnStatus => 'Status';

  @override
  String get staffAlertsColumnActions => 'Actions';

  @override
  String get staffAlertUnread => 'Unread';

  @override
  String get staffAlertRead => 'Read';

  @override
  String get staffAlertsEmptyTitle => 'No alerts';

  @override
  String get staffAlertsEmptyUnreadTitle => 'No unread alerts';

  @override
  String get staffAlertsEmptyDescription =>
      'Alerts about deadlines and incidents appear here.';

  @override
  String get staffAlertsErrorTitle => 'Alerts did not load';

  @override
  String get staffAlertsErrorDescription => 'Try again in a moment.';

  @override
  String get staffAlertTypeCaseDeadline80 => 'Case at 80 % of its deadline';

  @override
  String get staffAlertTypeCaseOverdue => 'Case overdue';

  @override
  String get staffAlertTypeEmergencyAdminActivity => 'Emergency admin activity';

  @override
  String get staffAlertTypeDailyUsersThreshold => 'User-count warning';

  @override
  String get staffAlertTypeIncidentRegistered => 'Incident registered';

  @override
  String get staffAlertTypeIncidentDeadline75 =>
      'Incident at 75 % of its deadline';

  @override
  String get staffAlertTypeIncidentOverdue => 'Incident overdue';

  @override
  String get staffAlertTypeDeletionDueSoon => 'Deletion due soon';

  @override
  String get staffAlertTypeStaffAccountLocked => 'Staff account locked';

  @override
  String get staffAlertTypeAgeReviewQueued => 'Age review waiting';

  @override
  String get staffAlertTypeAuditChainMismatch => 'Audit log check failed';

  @override
  String get staffAlertTypeUnknown => 'Alert';

  @override
  String get staffAlertOpenCase => 'Open case';

  @override
  String get staffAlertOpenCaseGroup => 'Open case group';

  @override
  String get staffAlertOpenIncident => 'Open incident';

  @override
  String get staffAlertOpenUser => 'Open user';

  @override
  String get staffAlertOpenUserCount => 'Open user count';

  @override
  String get staffAlertOpenAgeReviews => 'Open age reviews';

  @override
  String staffAlertOpenSemantics(String title) {
    return 'Open the alert: $title';
  }

  @override
  String get staffAlertMarkRead => 'Mark as read';

  @override
  String staffAlertMarkReadSemantics(String title) {
    return 'Mark as read: $title';
  }

  @override
  String get staffAlertErrorForbidden => 'Your role cannot open alerts.';

  @override
  String get staffAlertErrorNotFound => 'This alert was not found.';

  @override
  String get staffAlertError =>
      'The alert could not be marked as read. Try again.';

  @override
  String get queueStaffAlerts => 'Alerts';

  @override
  String get queueStopWords => 'Stop words';

  @override
  String get stopWordsTitle => 'Stop words';

  @override
  String get stopWordsTableLabel =>
      'Stop words: terms that screen events before publication';

  @override
  String get stopWordsDescription =>
      'Terms in Kazakh, Russian and English that screen events before publication. A clear match refuses publication citing rule P19; an ambiguous match sends the event to review.';

  @override
  String get stopWordsFilterAll => 'All';

  @override
  String get stopWordsAdd => 'Add a term';

  @override
  String get stopWordsColumnTerm => 'Term';

  @override
  String get stopWordsColumnLanguage => 'Language';

  @override
  String get stopWordsColumnSeverity => 'Severity';

  @override
  String get stopWordsColumnAdded => 'Added';

  @override
  String get stopWordsColumnUpdated => 'Updated';

  @override
  String get stopWordsColumnActions => 'Actions';

  @override
  String stopWordActionsSemantics(String term) {
    return 'Actions for the term $term';
  }

  @override
  String get stopWordsEmptyTitle => 'No stop words';

  @override
  String get stopWordsEmptyDescription => 'No term matches these filters.';

  @override
  String get stopWordsEmptyUnfilteredDescription =>
      'The list has no terms yet.';

  @override
  String get stopWordsErrorTitle => 'Stop words did not load';

  @override
  String get stopWordsErrorDescription => 'Try again in a moment.';

  @override
  String get stopWordLanguageKk => 'Kazakh';

  @override
  String get stopWordLanguageRu => 'Russian';

  @override
  String get stopWordLanguageEn => 'English';

  @override
  String get stopWordSeverityClear => 'Clear';

  @override
  String get stopWordSeverityAmbiguous => 'Ambiguous';

  @override
  String get stopWordSeverityClearHint =>
      'A match refuses publication citing rule P19.';

  @override
  String get stopWordSeverityAmbiguousHint =>
      'A match sends the event to review.';

  @override
  String stopWordDateBy(String date, String name) {
    return '$date, $name';
  }

  @override
  String get stopWordTermLabel => 'Term';

  @override
  String get stopWordTermHelper => '1 to 100 characters.';

  @override
  String get stopWordTermError => 'Write a term of 1 to 100 characters.';

  @override
  String get stopWordLanguageLabel => 'Language';

  @override
  String get stopWordSeverityLabel => 'Severity';

  @override
  String get stopWordAddTitle => 'Add a stop word';

  @override
  String get stopWordAddDescription =>
      'A clear match refuses publication citing rule P19. An ambiguous match sends the event to review. The change is saved with your name.';

  @override
  String get stopWordAddSubmit => 'Add';

  @override
  String get stopWordAdded => 'Stop word added.';

  @override
  String get stopWordEdit => 'Edit';

  @override
  String stopWordEditSemantics(String term) {
    return 'Edit the term $term';
  }

  @override
  String get stopWordEditTitle => 'Edit a stop word';

  @override
  String get stopWordEditDescription =>
      'Change the term or its severity, for example when a legitimate text matched. The language stays the same. The change is saved with your name.';

  @override
  String get stopWordEditSubmit => 'Save';

  @override
  String get stopWordEditUnchanged => 'Change the term or the severity first.';

  @override
  String get stopWordSaved => 'Stop word saved.';

  @override
  String get stopWordReasonOptionalLabel => 'Reason (optional)';

  @override
  String get stopWordReasonOptionalHelper =>
      'Why you change it. 5 to 1000 characters.';

  @override
  String get stopWordReasonOptionalError =>
      'Write a reason of 5 to 1000 characters or leave it empty.';

  @override
  String get stopWordRemove => 'Remove';

  @override
  String stopWordRemoveSemantics(String term) {
    return 'Remove the term $term';
  }

  @override
  String get stopWordRemoveTitle => 'Remove from screening';

  @override
  String stopWordRemoveDescription(String term) {
    return 'Screening stops using the term \"$term\". The removal is saved with your reason and cannot be edited or deleted.';
  }

  @override
  String get stopWordRemoveSubmit => 'Remove';

  @override
  String get stopWordReasonLabel => 'Reason';

  @override
  String get stopWordReasonHelper => 'Why you remove it. 5 to 1000 characters.';

  @override
  String get stopWordReasonError => 'Write a reason of 5 to 1000 characters.';

  @override
  String get stopWordRemoved => 'Term removed.';

  @override
  String get stopWordErrorTitle => 'The change was not saved';

  @override
  String get stopWordError => 'Try again in a moment.';

  @override
  String get stopWordErrorForbidden =>
      'Your role cannot change the stop words.';

  @override
  String get stopWordErrorDuplicate =>
      'This term is already on the list for this language.';

  @override
  String get stopWordErrorNotFound =>
      'This term was not found. The list is reloaded.';

  @override
  String get stopWordErrorArchived =>
      'This term was already removed. The list is reloaded.';

  @override
  String get webPushPromptTitle => 'Get deadline alerts in your browser';

  @override
  String get webPushPromptDescription =>
      'When a case reaches 80 % of its legal deadline, you get an e-mail and a browser notification, even when this tab is not in front of you. Your browser will ask for permission next.';

  @override
  String get webPushAllow => 'Allow notifications';

  @override
  String get webPushNotNow => 'Not now';

  @override
  String get webPushOffTitle => 'Browser notifications are off';

  @override
  String get webPushOffUnsupported =>
      'This browser cannot show push notifications. The alerts below and the badge in the sidebar still work, and the 80 % alert is also sent by e-mail.';

  @override
  String get webPushOffDenied =>
      'Notifications are blocked for this site. To turn them on, open the site settings of your browser (the icon next to the address), allow notifications for this site and reload the page.';

  @override
  String get webPushOffDismissed =>
      'Turn them on to get an alert when a case reaches 80 % of its deadline while this tab is in the background.';

  @override
  String get webPushOffFailed =>
      'Notifications are allowed, but this browser could not be registered for them. The alerts below and the badge still work.';

  @override
  String get webPushTryAgain => 'Try again';

  @override
  String get userActionCaseDescription =>
      'Opened by staff from the user profile to apply a moderation action.';

  @override
  String get moderationErrorDateTimeRequired => 'Enter the date and time.';

  @override
  String get caseDeadlineWasDue => 'Was due';

  @override
  String get caseReporterNone => 'No reporter';

  @override
  String get caseReporterStaff => 'Staff';

  @override
  String get caseSectionStaffReport => 'Found by staff';

  @override
  String get caseFactRegisteredBy => 'Registered by';

  @override
  String get inviteFilePreviewCaseNumber => '[reporter\'s case number]';

  @override
  String get moderationBackToQueue => 'Back to the queue';

  @override
  String get queueCaseSearchHint => 'Case number, for example KZ-2026-000002';

  @override
  String get queueCaseSearchSubmit => 'Open case';

  @override
  String get queueCaseNotFound => 'No case has this number.';

  @override
  String get caseAppealFactAction => 'Appealed action';

  @override
  String get caseAppealFactRule => 'Rule';

  @override
  String get caseAppealFactReason => 'Reason';

  @override
  String get caseAppealFactActionDate => 'Applied';

  @override
  String get caseAppealActionError =>
      'The appealed decision could not be loaded';

  @override
  String get caseAppealActionLoading => 'Loading the appealed decision';

  @override
  String userActionNotApplied(String reason) {
    return 'The case was registered, but the action was not applied. $reason';
  }

  @override
  String caseReplyTextNumberHelper(String placeholder) {
    return '$placeholder is replaced with each reporter’s own case number.';
  }

  @override
  String get caseEventReasonPostReviewFlagged =>
      'Published automatically, flagged for review';

  @override
  String get caseEventReasonStopWordMatch => 'Stop-word match';

  @override
  String get caseDeadlineClosed => 'Deadline';

  @override
  String inviteFileDocumentTitle(String id) {
    return 'Invitation file $id';
  }
}
