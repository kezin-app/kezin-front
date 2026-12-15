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
  String eventIdValue(String id) {
    return 'Event id: $id';
  }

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
  String eventRestrictionAgeRange(int min, int max) {
    return 'Age: $min to $max';
  }

  @override
  String eventRestrictionAgeFrom(int min) {
    return 'Age: from $min';
  }

  @override
  String eventRestrictionAgeTo(int max) {
    return 'Age: up to $max';
  }

  @override
  String eventRestrictionGender(String gender) {
    return 'gender: $gender';
  }

  @override
  String eventRestrictionReason(String reason) {
    return 'reason: $reason';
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

  @override
  String get eventTabsLabel => 'Event sections';

  @override
  String get eventTabDetails => 'Details';

  @override
  String get eventTabAttendance => 'Attendance';

  @override
  String get attendanceLoading => 'Loading the attendance';

  @override
  String get attendanceErrorTitle => 'Attendance did not load';

  @override
  String get attendanceUnavailableTitle => 'Attendance is not available';

  @override
  String get attendanceUnavailableDescription =>
      'A cancelled or unpublished event has no attendance.';

  @override
  String attendanceInsideWindowTitle(String time) {
    return 'Read-only until $time';
  }

  @override
  String get attendanceInsideWindowMessage =>
      'The Organizer corrects the records in the app until the event ends plus 24 hours. Staff can correct them after that.';

  @override
  String get attendanceRoleReadOnlyTitle => 'Your role reads attendance only';

  @override
  String get attendanceRoleReadOnlyMessage =>
      'Moderators and administrators correct the records.';

  @override
  String get attendanceFactWindow => 'The Organizer\'s window closes';

  @override
  String get attendanceFactRecords => 'Participant records';

  @override
  String get attendanceFactConfirmations => 'Confirmations';

  @override
  String get attendanceTableLabel => 'Attendance of the event';

  @override
  String get attendanceColumnPerson => 'Person';

  @override
  String get attendanceColumnRecord => 'Record';

  @override
  String get attendanceColumnMethods => 'Methods';

  @override
  String get attendanceColumnCreatedBy => 'Created by';

  @override
  String get attendanceColumnCorrections => 'Corrections';

  @override
  String get attendanceNoCorrections => 'No corrections';

  @override
  String get attendanceEmptyTitle => 'No participants';

  @override
  String get attendanceEmptyDescription => 'Nobody has joined this event.';

  @override
  String get attendanceRecorded => 'Recorded';

  @override
  String get attendanceNoRecord => 'No record';

  @override
  String get attendanceMethodQr => 'QR code';

  @override
  String get attendanceMethodCheckoff => 'Check-off by the Organizer';

  @override
  String get attendanceMethodModerator => 'Moderator';

  @override
  String get attendanceMethodAuthor => 'Author';

  @override
  String get attendanceActorParticipant => 'Participant';

  @override
  String attendanceActor(String name, String role) {
    return '$name ($role)';
  }

  @override
  String attendanceOrganizerRow(String name) {
    return '$name (Organizer)';
  }

  @override
  String get attendanceAuthorLocked => 'Automatic record, read-only';

  @override
  String get attendanceCorrectionAdded => 'Added';

  @override
  String get attendanceCorrectionRemoved => 'Removed';

  @override
  String get attendanceCorrectionFromCase => 'From a dispute case';

  @override
  String get attendanceColumnActions => 'Actions';

  @override
  String get attendanceAdd => 'Add record';

  @override
  String get attendanceRemove => 'Remove record';

  @override
  String attendanceAddSemantics(String name) {
    return 'Add an attendance record for $name';
  }

  @override
  String attendanceRemoveSemantics(String name) {
    return 'Remove the attendance record of $name';
  }

  @override
  String get attendanceCancel => 'Cancel';

  @override
  String attendanceAddTitle(String name) {
    return 'Add a record for $name';
  }

  @override
  String attendanceRemoveTitle(String name) {
    return 'Remove the record of $name';
  }

  @override
  String get attendanceAddDescription =>
      'The record is added with the method moderator. Reliability, the attendance rate and the metrics are recalculated by the server. The correction is logged and cannot be edited or deleted.';

  @override
  String get attendanceRemoveDescription =>
      'The record is removed. Reliability, the attendance rate and the metrics are recalculated by the server. The correction is logged and cannot be edited or deleted.';

  @override
  String get attendanceReasonLabel => 'Reason';

  @override
  String get attendanceReasonHelper =>
      'Say why the record changes, 5 to 500 characters.';

  @override
  String get attendanceCorrectionReasonError =>
      'Write a reason of 5 to 500 characters.';

  @override
  String get attendanceLinkedToCase =>
      'The correction is linked to the dispute case.';

  @override
  String get attendanceCorrectionErrorTitle => 'The record was not changed';

  @override
  String get attendanceCorrectionError =>
      'The correction could not be saved. Try again in a moment.';

  @override
  String get attendanceErrorNotParticipant =>
      'This person was not a participant of the event, so they cannot get a record.';

  @override
  String get attendanceErrorAuthorLocked =>
      'The Organizer\'s automatic record cannot be changed.';

  @override
  String get attendanceErrorAlreadyExists =>
      'This person already has a record. The tab is reloaded.';

  @override
  String get attendanceErrorRecordNotFound =>
      'This person has no record to remove. The tab is reloaded.';

  @override
  String get attendanceErrorWindowOpen =>
      'The Organizer can still correct the records in the app. The tab is reloaded.';

  @override
  String get attendanceErrorCaseLinkInvalid =>
      'The dispute case does not match this event.';

  @override
  String get attendanceAddedSnackbar => 'Record added.';

  @override
  String get attendanceRemovedSnackbar => 'Record removed.';

  @override
  String get attendanceFromCaseTitle => 'Opened from a dispute case';

  @override
  String get attendanceFromCaseMessage =>
      'Corrections are linked to the case. Return to it to reply to the reporter within its deadline.';

  @override
  String get attendanceReturnToCase => 'Return to the case';

  @override
  String get eventCancelCodeWeatherOrForceMajeure => 'Weather or force majeure';

  @override
  String get eventCancelCodeNotEnoughParticipants => 'Not enough participants';

  @override
  String get eventCancelCodeOrganizerCannotAttend =>
      'The organizer cannot attend';

  @override
  String get eventCancelCodeVenueUnavailable => 'The venue is unavailable';

  @override
  String get eventCancelCodeOther => 'Other';

  @override
  String get eventCancelCodeAccountDeleted => 'The account was deleted';

  @override
  String get eventCancelCodeModeratorDecision => 'Moderator decision';

  @override
  String get eventCancelReasonText => 'Cancellation comment';

  @override
  String eventDocumentTitle(String id) {
    return 'Event $id';
  }
}
