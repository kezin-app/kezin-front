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
  String get queueFiltersClose => 'Close filters';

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
  String get queueColumnKind => 'Kind';

  @override
  String get queueColumnTarget => 'Target';

  @override
  String get queueColumnCategory => 'Category';

  @override
  String get queueColumnSeverity => 'Severity';

  @override
  String get queueColumnStatus => 'Status';

  @override
  String get queueColumnReports => 'Reports';

  @override
  String get queueColumnAssignee => 'Assignee';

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
}
