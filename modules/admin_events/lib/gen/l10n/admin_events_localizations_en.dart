// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminEventsLocalizationsEn extends AdminEventsLocalizations {
  AdminEventsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsDescription => 'Find any Public or Private Event.';

  @override
  String get eventsTableLabel => 'Events';

  @override
  String get eventsSearchLabel => 'Search events by id or title';

  @override
  String get eventsSearchPlaceholder => 'Event id or title';

  @override
  String get eventsRefresh => 'Refresh';

  @override
  String get eventsRetry => 'Try again';

  @override
  String get eventsFilters => 'Filters';

  @override
  String eventsFiltersWithCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get eventsFiltersSubtitle => 'Narrow the list';

  @override
  String get eventsFiltersReset => 'Reset';

  @override
  String get eventsFiltersApply => 'Apply';

  @override
  String get eventsFilterCancel => 'Cancel';

  @override
  String get eventsFilterAll => 'All';

  @override
  String get eventsFilterState => 'State';

  @override
  String get eventsFilterKind => 'Kind';

  @override
  String get eventsFilterPostReviewFlagged => 'Flagged after publication';

  @override
  String get eventsFilterOrganizer => 'Organizer id';

  @override
  String get eventsFilterOrganizerHelper => 'The user id from a profile.';

  @override
  String get eventsFilterStartRange => 'Start between';

  @override
  String get eventsColumnTitle => 'Title';

  @override
  String get eventsColumnKind => 'Kind';

  @override
  String get eventsColumnOrganizer => 'Organizer';

  @override
  String get eventsColumnStart => 'Start';

  @override
  String get eventsColumnCreated => 'Created';

  @override
  String get eventsColumnReviewDue => 'Review due';

  @override
  String get eventsColumnState => 'State';

  @override
  String get eventsColumnFlags => 'Review flags';

  @override
  String get eventsFlagAlwaysReview => 'Always reviewed';

  @override
  String get eventsFlagPostReview => 'Flagged after publication';

  @override
  String get eventsEmptyValue => '-';

  @override
  String get eventsDeletedUser => 'Deleted user';

  @override
  String get eventsEmptyTitle => 'No events';

  @override
  String get eventsEmptyDescription => 'There are no events yet.';

  @override
  String get eventsEmptyFilteredDescription =>
      'No event matches the search and filters.';

  @override
  String get eventsErrorTitle => 'Events did not load';

  @override
  String get eventsErrorDescription => 'Try again in a moment.';

  @override
  String get eventsOfflineTitle => 'No connection';

  @override
  String get eventsOfflineDescription => 'Check the connection and try again.';

  @override
  String get eventsError => 'The events could not be loaded.';

  @override
  String get eventsErrorInvalid => 'The search or the filters are not valid.';

  @override
  String get eventsErrorForbidden => 'Not available for your role.';

  @override
  String eventsPagination(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get eventKindPublic => 'Public';

  @override
  String get eventKindPrivate => 'Private';

  @override
  String get eventStateDraft => 'Draft';

  @override
  String get eventStateUnderReview => 'In review';

  @override
  String get eventStatePublished => 'Published';

  @override
  String get eventStateHidden => 'Hidden';

  @override
  String get eventStateCancelled => 'Cancelled';

  @override
  String get eventStateCompleted => 'Completed';

  @override
  String get eventReviewReasonPilot => 'Pilot period';

  @override
  String get eventReviewReasonTwoPerson => 'Two-person event';

  @override
  String get eventReviewReasonGenderRestricted => 'Gender restriction';

  @override
  String get eventReviewReasonStopWordAmbiguous => 'Stop word, unclear';

  @override
  String get eventReviewReasonStopWordAutoHidden =>
      'Stop word, hidden automatically';

  @override
  String get eventJoinOpen => 'Open joining';

  @override
  String get eventJoinApproval => 'Approval needed';

  @override
  String get eventLanguageRu => 'Russian';

  @override
  String get eventLanguageKk => 'Kazakh';

  @override
  String get eventLanguageEn => 'English';

  @override
  String get eventLanguageOther => 'Other';

  @override
  String get eventGenderFemale => 'Women';

  @override
  String get eventGenderMale => 'Men';

  @override
  String get eventActorOrganizer => 'Organizer';

  @override
  String get eventActorModerator => 'Moderator';

  @override
  String get eventActorSystem => 'System';

  @override
  String get eventRecordingPending => 'Not recorded yet';

  @override
  String get eventRecordingRecorded => 'Recorded';

  @override
  String get eventRecordingNotRecorded => 'Not recorded';

  @override
  String get eventYes => 'Yes';

  @override
  String get eventNo => 'No';

  @override
  String get eventLoading => 'Loading the event';

  @override
  String get eventRefresh => 'Refresh';

  @override
  String get eventBack => 'Back';

  @override
  String get eventNotFoundTitle => 'Event not found';

  @override
  String get eventNotFoundDescription =>
      'It may have been removed or the id is wrong.';

  @override
  String get eventSectionOverview => 'Event';

  @override
  String get eventSectionReview => 'Review routing';

  @override
  String get eventSectionStatus => 'Return, hiding and cancellation';

  @override
  String get eventSectionContent => 'Description and photos';

  @override
  String get eventSectionHistory => 'State history';

  @override
  String get eventSectionChanges => 'Edits';

  @override
  String get eventFactId => 'Event id';

  @override
  String get eventFactOrganizer => 'Organizer';

  @override
  String get eventFactCategory => 'Category';

  @override
  String get eventFactLanguages => 'Languages';

  @override
  String get eventFactWhen => 'When';

  @override
  String get eventFactCity => 'City and district';

  @override
  String get eventFactAddress => 'Address';

  @override
  String get eventFactPrivateAddress => 'Address (shown to staff only)';

  @override
  String get eventFactMeetingPoint => 'Meeting point';

  @override
  String get eventFactCapacity => 'Places';

  @override
  String get eventFactJoinPolicy => 'Joining';

  @override
  String get eventFactCounts => 'Participants';

  @override
  String eventCountsValue(int going, int confirmed, int waitlist, int pending) {
    return '$going going, $confirmed confirmed, $waitlist waitlisted, $pending pending';
  }

  @override
  String get eventFactRecording => 'Attendance recording';

  @override
  String get eventFactCreated => 'Created';

  @override
  String get eventFactFirstPublished => 'First published';

  @override
  String get eventFactRestriction => 'Age and gender restriction';

  @override
  String eventRestrictionValue(
    String ageMin,
    String ageMax,
    String gender,
    String justification,
  ) {
    return 'Age from $ageMin to $ageMax; gender: $gender; reason: $justification';
  }

  @override
  String eventRangeSameDay(String date, String from, String to) {
    return '$date, $from - $to';
  }

  @override
  String get eventOpenOrganizer => 'Open the Organizer\'s profile';

  @override
  String get eventReviewReasons => 'Review reasons';

  @override
  String get eventReviewAlways => 'Always reviewed';

  @override
  String get eventReviewRequested => 'Review requested';

  @override
  String get eventReviewTarget => 'Target deadline';

  @override
  String get eventReviewMaximum => 'Maximum deadline';

  @override
  String get eventReviewPostFlag => 'Flagged after publication';

  @override
  String get eventReviewRound => 'Review round';

  @override
  String get eventOpenReviewCase => 'Open the review case';

  @override
  String get eventReturnReason => 'Return reason';

  @override
  String get eventHiddenReason => 'Hiding reason';

  @override
  String get eventRemovedAt => 'Removed';

  @override
  String get eventUnpublishedByAccount =>
      'Unpublished because of the account status';

  @override
  String get eventCancelledBy => 'Cancelled by';

  @override
  String get eventCancelledAt => 'Cancelled';

  @override
  String get eventCancelReason => 'Cancellation reason';

  @override
  String get eventCancelCounted => 'Counted in reputation';

  @override
  String get eventHistoryEmpty => 'No steps yet.';

  @override
  String eventHistoryFrom(String state) {
    return 'From: $state';
  }

  @override
  String get eventChangesEmpty => 'The event was not edited after publication.';

  @override
  String get eventChangeEdited => 'Edited';

  @override
  String get eventChangeWithinTwoHours => 'Within two hours of the start';

  @override
  String get eventChangeCountedAsCancellation => 'Counted as a cancellation';

  @override
  String get eventOpenCase => 'Open the case';
}
