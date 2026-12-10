// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientEventsLocalizationsEn extends ClientEventsLocalizations {
  ClientEventsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get eventPageTitle => 'Event';

  @override
  String get eventPageLoadingTitle => 'Loading the event';

  @override
  String get eventPageLoadingDescription => 'Just a moment.';

  @override
  String get eventPageNotFoundTitle => 'Event not found';

  @override
  String get eventPageNotFoundDescription =>
      'It may have been removed or is no longer available.';

  @override
  String get eventPageBack => 'Back';

  @override
  String get eventPageRetry => 'Try again';

  @override
  String get eventPageErrorTitle => 'Couldn\'t load the event';

  @override
  String get eventPageOfflineTitle => 'No connection';

  @override
  String get eventPageOfflineDescription =>
      'Connect to the internet and try again.';

  @override
  String get eventPageRateLimitedTitle => 'Too many requests';

  @override
  String get eventPageRateLimitedDescription => 'Try again in a minute.';

  @override
  String get eventPageEnded => 'Event ended';

  @override
  String get eventPageCancelled => 'Event cancelled';

  @override
  String eventPageCancelledReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get eventPageAboutTitle => 'About the event';

  @override
  String eventPageDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String eventPageTimeRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.Hm(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString – $endString';
  }

  @override
  String eventPageTimeStart(DateTime start) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString';
  }

  @override
  String eventPageParticipants(int participants, int capacity) {
    return '$participants of $capacity going';
  }

  @override
  String eventPageSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '$count seat left',
    );
    return '$_temp0';
  }

  @override
  String get eventPageFull => 'Full';

  @override
  String get eventPageFullWaitlist => 'Full · Waitlist';

  @override
  String eventPageLanguages(String languages) {
    return 'Languages: $languages';
  }

  @override
  String get eventPageLanguageRu => 'Russian';

  @override
  String get eventPageLanguageKk => 'Kazakh';

  @override
  String get eventPageLanguageEn => 'English';

  @override
  String get eventPageLanguageOther => 'other';

  @override
  String eventPageSkillLevel(String level) {
    return 'Level: $level';
  }

  @override
  String get eventPageSkillAny => 'any';

  @override
  String get eventPageSkillBeginner => 'beginner';

  @override
  String get eventPageSkillIntermediate => 'intermediate';

  @override
  String get eventPageSkillAdvanced => 'advanced';

  @override
  String eventPageEquipment(String equipment) {
    return 'Bring: $equipment';
  }

  @override
  String eventPageCostOutside(int amount, String covers) {
    return 'Paid outside Kezin: $amount ₸ — $covers';
  }

  @override
  String eventPageCostHowPaid(String howPaid) {
    return 'How to pay: $howPaid';
  }

  @override
  String get eventPageOrganizerTitle => 'Organizer';

  @override
  String eventPageOrganizerCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events posted',
      one: '$count event posted',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attended',
      one: '$count attended',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttendance(String rate) {
    return 'Attendance $rate';
  }

  @override
  String eventPageOrganizerAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get eventPageOrganizerAttendanceNone => '—';

  @override
  String get eventPageCommercial => 'Commercial';

  @override
  String get eventPageWhereTitle => 'Where';

  @override
  String get eventPagePlaceTitle => 'Event place';

  @override
  String get eventPageMeetingPointTitle => 'Meeting point';

  @override
  String eventPageOrganizerNameRole(String name) {
    return '$name · event author';
  }

  @override
  String eventPageMeetLabel(String address) {
    return 'Meeting point: $address';
  }

  @override
  String eventPageMeetLabelNote(String address, String note) {
    return 'Meeting point: $address ($note)';
  }

  @override
  String eventPageVisitLabel(String address) {
    return 'Event: $address';
  }

  @override
  String get eventPageRoute => 'Route';

  @override
  String get eventPageMeetMarker => 'Meeting point';

  @override
  String get eventPageVisitMarker => 'Event location';

  @override
  String eventPagePlaceHoursOpen(String intervals) {
    return 'Open $intervals';
  }

  @override
  String get eventPagePlaceHoursClosed => 'Closed on this date';

  @override
  String eventPagePlaceHoursAsOf(String hours, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$hours · as of $dateString';
  }

  @override
  String get eventPagePlaceHoursUnknown => 'Hours not specified';

  @override
  String get eventEditorTitle => 'New event';

  @override
  String get eventEditorClose => 'Close';

  @override
  String get eventEditorLoadingTitle => 'Opening the form';

  @override
  String get eventEditorChoiceTitle => 'You have an unfinished event';

  @override
  String get eventEditorChoiceDescription =>
      'Continue where you stopped or start a new one.';

  @override
  String get eventEditorContinueDraft => 'Continue draft';

  @override
  String get eventEditorNewEvent => 'New event';

  @override
  String get eventEditorVisibilityLabel => 'Who can see the event';

  @override
  String get eventEditorVisibilityPublic => 'Public';

  @override
  String get eventEditorVisibilityPrivate => 'Private';

  @override
  String get eventEditorTitleLabel => 'Title';

  @override
  String get eventEditorDescriptionLabel => 'Description';

  @override
  String get eventEditorCategoryLabel => 'Category';

  @override
  String get eventEditorCategoryPlaceholder => 'Choose a category';

  @override
  String get eventEditorCategoriesEmpty => 'No categories yet';

  @override
  String get eventEditorCategoriesFailed =>
      'Categories did not load. Your input is kept.';

  @override
  String get eventEditorStartDate => 'Start date';

  @override
  String get eventEditorStartTime => 'Start time';

  @override
  String get eventEditorEndDate => 'End date';

  @override
  String get eventEditorEndTime => 'End time';

  @override
  String get eventEditorTimezone => 'Almaty time';

  @override
  String get eventEditorPickerConfirm => 'Confirm';

  @override
  String get eventEditorPickerDone => 'Done';

  @override
  String get eventEditorCapacityLabel => 'Number of people';

  @override
  String get eventEditorCapacityHelper => 'Including you, at least 2';

  @override
  String get eventEditorJoinPolicyLabel => 'How people join';

  @override
  String get eventEditorJoinOpen => 'Open';

  @override
  String get eventEditorJoinApproval => 'By approval';

  @override
  String get eventEditorJoinOpenDescription =>
      'People join right away while there are seats.';

  @override
  String get eventEditorJoinApprovalDescription =>
      'You confirm each participant.';

  @override
  String get eventEditorSectionWhen => 'When';

  @override
  String get eventEditorSectionWhere => 'Where';

  @override
  String get eventEditorSectionWho => 'Who can join';

  @override
  String get eventEditorSectionExtra => 'Additional';

  @override
  String get eventEditorJoinAdjusted =>
      'A public event for 2 people needs your approval for each request, so it was switched to By approval.';

  @override
  String get eventEditorLanguagesLabel => 'Event languages';

  @override
  String get eventEditorLanguagesAdd => 'Add language';

  @override
  String get eventEditorLanguagesPlaceholder => 'Choose languages';

  @override
  String get eventEditorLanguageRu => 'Russian';

  @override
  String get eventEditorLanguageKk => 'Kazakh';

  @override
  String get eventEditorLanguageEn => 'English';

  @override
  String get eventEditorLanguageOther => 'Other';

  @override
  String get eventEditorRestrictionCheckbox => 'Add a restriction';

  @override
  String get eventEditorRestrictionDescription =>
      'By age or gender, always with a reason.';

  @override
  String get eventEditorAgeMinLabel => 'Minimum age';

  @override
  String get eventEditorAgeMaxLabel => 'Maximum age (optional)';

  @override
  String get eventEditorGenderLabel => 'Gender';

  @override
  String get eventEditorGenderPlaceholder => 'Any';

  @override
  String get eventEditorGenderFemale => 'Women';

  @override
  String get eventEditorGenderMale => 'Men';

  @override
  String get eventEditorJustificationLabel => 'Reason for the restriction';

  @override
  String get eventEditorJustificationPlaceholder => 'Choose a reason';

  @override
  String get eventEditorJustificationComfort =>
      'Comfort and trust in the group';

  @override
  String get eventEditorJustificationAge => 'Age-appropriate activity';

  @override
  String get eventEditorJustificationVenue => 'Venue or legal requirement';

  @override
  String get eventEditorSkillLabel => 'Skill level';

  @override
  String get eventEditorSkillPlaceholder => 'Not specified';

  @override
  String get eventEditorSkillAny => 'Any level';

  @override
  String get eventEditorSkillBeginner => 'Beginner';

  @override
  String get eventEditorSkillIntermediate => 'Intermediate';

  @override
  String get eventEditorSkillAdvanced => 'Advanced';

  @override
  String get eventEditorEquipmentLabel => 'Equipment';

  @override
  String get eventEditorEquipmentPlaceholder =>
      'For example, sneakers and water';

  @override
  String get eventEditorErrorRequired => 'Fill in this field';

  @override
  String get eventEditorErrorVisibility => 'Choose Public or Private';

  @override
  String eventEditorErrorLength(int min, int max) {
    return 'Use $min to $max characters';
  }

  @override
  String get eventEditorErrorStartInPast => 'The start must be in the future';

  @override
  String get eventEditorErrorEndBeforeStart =>
      'The end must be after the start';

  @override
  String get eventEditorErrorCapacity => 'At least 2 people: you and one more';

  @override
  String get eventEditorErrorAgeBelowAdult => 'The minimum is 18';

  @override
  String get eventEditorErrorAgeRange =>
      'The maximum must not be below the minimum';

  @override
  String get eventEditorErrorJustification =>
      'Choose a reason for the restriction';

  @override
  String get eventEditorErrorRestrictionEmpty =>
      'Set an age or a gender, or remove the restriction';

  @override
  String get eventPlaceTitle => 'Event location';

  @override
  String get eventPlaceTabPlaces => 'Popular places';

  @override
  String get eventPlaceTabAddress => 'Enter address';

  @override
  String get eventPlaceSearchLabel => 'Search by name';

  @override
  String get eventPlaceFitsCategory => 'Fits my category';

  @override
  String get eventPlaceGroupNature => 'Nature';

  @override
  String get eventPlaceGroupVenues => 'Venues';

  @override
  String get eventPlaceEmptyTitle => 'No places found';

  @override
  String get eventPlaceEmptyDescription =>
      'Try another name or enter an address.';

  @override
  String get eventPlaceErrorTitle => 'Places did not load';

  @override
  String get eventPlaceErrorDescription => 'You can still enter an address.';

  @override
  String get eventPlaceRetry => 'Try again';

  @override
  String eventPlaceUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meetups',
      one: '1 meetup',
      zero: 'No meetups yet',
    );
    return '$_temp0';
  }

  @override
  String eventPlaceHoursOpen(String hours) {
    return 'Open $hours';
  }

  @override
  String get eventPlaceClosedOnDate => 'Closed on this date';

  @override
  String get eventPlaceHoursUnknown => 'Hours not specified';

  @override
  String eventPlaceAsOf(String date) {
    return 'As of $date';
  }

  @override
  String get eventPlacePassRequired => 'Pass required';

  @override
  String get eventPlaceDetailTitle => 'Place';

  @override
  String get eventPlaceChoose => 'Choose this place';

  @override
  String get eventPlaceAbout => 'About the place';

  @override
  String get eventPlaceHowToGet => 'How to get there';

  @override
  String get eventPlaceTips => 'Tips';

  @override
  String get eventPlaceWeeklyHours => 'Opening hours';

  @override
  String get eventPlaceDayClosed => 'Closed';

  @override
  String get eventPlaceClosedAtTime => 'The place is closed at this time';

  @override
  String get eventPlaceAddressLabel => 'Address';

  @override
  String get eventPlaceAddressHint => 'Street, building or landmark';

  @override
  String get eventPlaceAddressNoResults => 'No addresses found';

  @override
  String get eventPlaceAddressUnavailableTitle =>
      'Address search is unavailable';

  @override
  String get eventPlaceAddressUnavailableDescription =>
      'You can save the address as you typed it.';

  @override
  String get eventPlaceUseTyped => 'Use this address';

  @override
  String get eventEditorLocationLabel => 'Event location';

  @override
  String get eventEditorLocationChoose => 'Choose a place or enter an address';

  @override
  String get eventEditorLocationChange => 'Change';

  @override
  String get eventEditorLocationNoPoint => 'The map point is not set yet';

  @override
  String get eventEditorMeetingPointLabel => 'Meeting point (optional)';

  @override
  String get eventEditorMeetingPointAdd => 'Add a meeting point';

  @override
  String get eventEditorMeetingPointRemove => 'Remove';

  @override
  String get eventEditorMeetingNoteLabel => 'Note for the meeting point';

  @override
  String get eventEditorPhotosLabel => 'Photos';

  @override
  String get eventEditorPhotosHint =>
      'Up to 5 photos, JPEG, PNG or HEIC, up to 10 MB each. The first one is the cover.';

  @override
  String get eventEditorPhotosAdd => 'Add photos';

  @override
  String get eventEditorPhotosAltLabel => 'Photos description';

  @override
  String get eventEditorPhotosAltHelper =>
      'Optional. One description for all photos: what they show, for people who cannot see them.';

  @override
  String get eventEditorPhotoCover => 'Cover';

  @override
  String get eventEditorPhotoMoveLeft => 'Move left';

  @override
  String get eventEditorPhotoMoveRight => 'Move right';

  @override
  String eventEditorPhotoPosition(int index, int total) {
    return 'Photo $index of $total';
  }

  @override
  String get eventEditorPhotoRemove => 'Remove photo';

  @override
  String eventEditorPhotoUploading(String filename) {
    return 'Uploading $filename';
  }

  @override
  String eventEditorPhotoTooLarge(String filename) {
    return '$filename is over 10 MB';
  }

  @override
  String eventEditorPhotoUnsupported(String filename) {
    return '$filename is not a JPEG, PNG or HEIC photo';
  }

  @override
  String eventEditorPhotoUnreadable(String filename) {
    return '$filename could not be used and was removed';
  }

  @override
  String eventEditorPhotoFailed(String filename) {
    return '$filename did not upload. Try adding it again.';
  }

  @override
  String get eventEditorPhotoDismiss => 'Got it';

  @override
  String get eventEditorPublish => 'Publish';

  @override
  String get eventEditorPublishFixFields =>
      'Fix the highlighted fields. Your draft is kept.';

  @override
  String get eventEditorPublished => 'Event published';

  @override
  String get eventEditorUnderReview =>
      'Sent for review. We will notify you when it is decided.';

  @override
  String get eventEditorRestrictedTitle => 'You cannot publish events now';

  @override
  String get eventEditorRestrictedDescription =>
      'Organizing is restricted on your account. Your draft is kept.';

  @override
  String get eventEditorRestrictedAppeal => 'Appeal';

  @override
  String get eventEditorRestrictedClose => 'Close';

  @override
  String get eventEditorProhibitedTitle => 'Publication refused';

  @override
  String get eventEditorProhibitedDescription =>
      'The title or description breaks rule P19 of the Community Rules: events for sexual purposes or dating are not allowed. Change the text and try again.';

  @override
  String get eventEditorProhibitedEdit => 'Edit the text';

  @override
  String get eventEditorPhotoInvalid =>
      'A photo cannot be used. Remove it and add it again.';

  @override
  String get eventEditorErrorPointMissing =>
      'Choose the address from the search so the map point is set';

  @override
  String get eventPageUnderReview => 'Under review';

  @override
  String get eventPageReturnedToDraft => 'Returned to draft';

  @override
  String eventPageReturnReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get eventActionJoin => 'Join';

  @override
  String get eventActionJoinWaitlist => 'Join waitlist';

  @override
  String get eventActionFullHint => 'No seats left. You can join the waitlist.';

  @override
  String get eventActionGoing => 'You are going';

  @override
  String get eventActionRequested => 'Request sent';

  @override
  String get eventActionWaitlisted => 'You are on the waitlist';

  @override
  String eventActionWaitlistedPosition(int position) {
    return 'You are on the waitlist, position $position';
  }

  @override
  String get eventActionRestricted => 'This event is not open to your profile.';

  @override
  String eventActionRestrictedWith(String restriction) {
    return 'This event is not open to your profile: $restriction';
  }

  @override
  String eventActionRestrictionNotice(String reason) {
    return 'Joining this event needs the Organizer\'s approval. $reason';
  }

  @override
  String get eventActionAppeal => 'Appeal';

  @override
  String get eventActionGenderTitle => 'Which gender should we note?';

  @override
  String get eventActionGenderDescription =>
      'This event is for one gender. Your answer stays private and is never shown to anyone.';

  @override
  String get eventActionGenderFemale => 'Female';

  @override
  String get eventActionGenderMale => 'Male';

  @override
  String get eventActionRetry => 'Retry';

  @override
  String get eventActionErrorFull =>
      'The event just filled up. You can join the waitlist.';

  @override
  String get eventActionErrorRestriction =>
      'You do not meet the restriction of this event.';

  @override
  String get eventActionErrorNotJoinable => 'You cannot join this event now.';

  @override
  String get eventActionErrorConfirmationWindow =>
      'You can confirm only within 24 hours before the start.';

  @override
  String get eventActionErrorOrganizer => 'You organize this event.';

  @override
  String get eventActionErrorJoinRight =>
      'This is a private event. You need an invitation or its link.';

  @override
  String get eventActionErrorGate =>
      'Finish the phone and agreement steps to join.';

  @override
  String get eventActionErrorStateChanged =>
      'Your status changed. The page is updated.';

  @override
  String get eventActionErrorUnavailable => 'This event is not available.';

  @override
  String get eventActionErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get eventActionErrorOffline => 'No connection. Nothing was sent.';

  @override
  String get pendingJoinLabel => 'joining this event';

  @override
  String get pendingJoinFullTitle => 'The event is full. Join the waitlist?';

  @override
  String get pendingJoinFullConfirm => 'Join waitlist';

  @override
  String get pendingJoinFullCancel => 'Not now';

  @override
  String get eventActionCancelRequest => 'Cancel request';

  @override
  String get eventEditTitle => 'Edit event';

  @override
  String get eventEditorSave => 'Save';

  @override
  String get eventEditorSaved => 'Saved';

  @override
  String get eventEditorSavedHidden =>
      'Saved. The event is hidden until a moderator reviews the new text.';

  @override
  String get eventEditNoticeTitle => 'Participants will be told';

  @override
  String get eventEditNoticeDescription =>
      'You changed the date, time or place. People who joined or wait are notified, their confirmations reset, and they can leave without a penalty for 24 hours.';

  @override
  String get eventEditNoticeConfirm => 'Save changes';

  @override
  String get eventEditNoticeKeep => 'Keep editing';

  @override
  String get eventEditErrorCapacity =>
      'The number of people cannot be below the number who joined.';

  @override
  String get eventEditErrorRestriction =>
      'A restriction cannot be added after people joined. Cancel the event and create it again.';

  @override
  String get eventEditErrorNotEditable => 'This event can no longer be edited.';

  @override
  String get eventEditLoadErrorTitle => 'The event did not load';

  @override
  String get eventEditLoadRetry => 'Try again';

  @override
  String get eventActionsButton => 'Actions';

  @override
  String get eventActionsTitle => 'Actions';

  @override
  String get eventActionEdit => 'Edit';

  @override
  String get eventPageHidden => 'Hidden until reviewed';

  @override
  String get eventActionLeaveWaitlist => 'Leave waitlist';

  @override
  String get eventActionConfirm => 'I\'m coming';

  @override
  String get eventActionReconfirm => 'Confirm again: I\'m coming';

  @override
  String get eventActionReconfirmHint =>
      'The Organizer changed the date, time or place. Please confirm again.';

  @override
  String get eventActionGoingConfirmed => 'You are going, confirmed';

  @override
  String get eventActionConfirmPromptTitle => 'Are you coming?';

  @override
  String get eventActionConfirmPromptDescription =>
      'The event starts within 24 hours. Let the Organizer know you are coming.';

  @override
  String get eventActionConfirmLater => 'Later';

  @override
  String get eventActionLeave => 'Leave';

  @override
  String get eventLeaveTitle => 'Leave this event?';

  @override
  String get eventLeaveSeatFreed => 'Your seat goes to someone else.';

  @override
  String get eventLeaveLateWithdrawal =>
      'The event starts in less than 2 hours. Leaving now is recorded privately as a late withdrawal.';

  @override
  String get eventLeaveNoImpact =>
      'The Organizer changed the event recently, so leaving has no impact on your record.';

  @override
  String get eventLeavePrivateNote =>
      'The address, the participant list and the chat disappear for you at once.';

  @override
  String get eventLeaveConfirm => 'Leave';

  @override
  String get eventLeaveCancel => 'Stay';

  @override
  String get eventPageChatEntry => 'Chat';

  @override
  String get privateLinkTitle => 'Invite link';

  @override
  String get privateLinkLoadErrorTitle => 'Could not load the link';

  @override
  String get privateLinkLoadErrorDescription =>
      'Check your connection and try again.';

  @override
  String get privateLinkRetry => 'Try again';

  @override
  String get privateLinkEmptyTitle => 'No invite link yet';

  @override
  String get privateLinkEmptyDescription =>
      'Create a link and send it to the people you want to invite. It works until the event starts.';

  @override
  String get privateLinkCreate => 'Create link';

  @override
  String privateLinkValidUntil(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Valid until $dateString, $timeString';
  }

  @override
  String privateLinkUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people joined with it',
      one: '1 person joined with it',
      zero: 'No one has joined with it yet',
    );
    return '$_temp0';
  }

  @override
  String privateLinkUsesOf(int count, int max) {
    return '$count of $max joins used';
  }

  @override
  String get privateLinkShare => 'Share link';

  @override
  String get privateLinkCopy => 'Copy link';

  @override
  String get privateLinkCopied => 'Copied';

  @override
  String get privateLinkExpiryLabel => 'Expiry date';

  @override
  String get privateLinkExpiryHelper =>
      'Optional. The link never works after the event starts.';

  @override
  String get privateLinkPickerConfirm => 'Done';

  @override
  String get privateLinkMaxUsesLabel => 'Number of joins';

  @override
  String get privateLinkMaxUsesHelper => '0 means no limit.';

  @override
  String get privateLinkSaveLimits => 'Save limits';

  @override
  String get privateLinkRegenerate => 'Create a new link';

  @override
  String get privateLinkRegenerateTitle => 'Create a new link?';

  @override
  String get privateLinkRegenerateDescription =>
      'The old link stops working at once.';

  @override
  String get privateLinkRevoke => 'Revoke link';

  @override
  String get privateLinkRevokeTitle => 'Revoke the link?';

  @override
  String get privateLinkRevokeDescription =>
      'The link stops working at once. You can create a new one later.';

  @override
  String get privateLinkCancel => 'Cancel';

  @override
  String get privateLinkErrorExpiry =>
      'The expiry date must be in the future and before the event starts.';

  @override
  String get privateLinkErrorMaxUses =>
      'The limit cannot be lower than the number of people who already joined.';

  @override
  String get privateLinkErrorStarted =>
      'The event has started, so its link can no longer be changed.';

  @override
  String get privateLinkErrorOffline => 'No connection. Try again.';

  @override
  String get privateLinkErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get eventCancelAction => 'Cancel the event';

  @override
  String get eventCancelTitle => 'Cancel the event?';

  @override
  String get eventCancelDescription =>
      'Choose a reason. People who joined or wait are notified. If nobody joined, or nobody besides you confirmed, it is not counted in your reputation.';

  @override
  String get eventCancelReasonWeather => 'Weather or force majeure';

  @override
  String get eventCancelReasonNotEnough => 'Not enough participants';

  @override
  String get eventCancelReasonCannotAttend => 'I cannot attend';

  @override
  String get eventCancelReasonVenue => 'Venue unavailable';

  @override
  String get eventCancelReasonOther => 'Other';

  @override
  String get eventCancelTextLabel => 'Tell us more';

  @override
  String get eventCancelSubmit => 'Cancel the event';

  @override
  String get eventCancelKeep => 'Keep the event';

  @override
  String get eventCancelDone => 'Event cancelled';

  @override
  String get eventCancelNotCounted =>
      'Event cancelled. It is not counted in your reputation.';

  @override
  String get eventCancelNotCancellable =>
      'This event can no longer be cancelled.';

  @override
  String get eventMembersTitle => 'Participants';

  @override
  String get eventMembersOrganizer => 'Organizer';

  @override
  String get eventMembersLoading => 'Loading participants';

  @override
  String get eventMembersShowMore => 'Show more';

  @override
  String get eventShare => 'Share';

  @override
  String get eventShareAskOrganizer => 'Ask the organizer for an invite';

  @override
  String get eventShareNoLinkTitle => 'No invite link yet';

  @override
  String get eventShareNoLinkDescription =>
      'Create a link to share this private event.';

  @override
  String get eventShareCreateLink => 'Create link';

  @override
  String get eventActionShowQr => 'Show QR';

  @override
  String get eventActionQrWindow =>
      'The QR code works from 1 hour before the start until 2 hours after the end.';

  @override
  String get eventSaveAdd => 'Save event';

  @override
  String get eventSaveRemove => 'Remove from saved';

  @override
  String get eventSaveFailedAdd => 'Could not save the event. Try again.';

  @override
  String get eventSaveFailedRemove =>
      'Could not remove the event from saved. Try again.';

  @override
  String get pendingSaveLabel => 'saving this event';

  @override
  String get eventActionDuplicate => 'Duplicate';

  @override
  String get eventPageMenu => 'More';

  @override
  String get eventPageReport => 'Report';

  @override
  String get eventPageReportPhoto => 'Report photo';

  @override
  String get privateInviteTitle => 'Private event';

  @override
  String get privateInvitePrivate => 'Private';

  @override
  String privateInviteWhen(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString';
  }

  @override
  String privateInviteOrganizer(String name) {
    return 'Organizer: $name';
  }

  @override
  String get privateInviteHidden =>
      'The place and the participants are shown after you join.';

  @override
  String get privateInviteJoin => 'Join';

  @override
  String get privateInviteInvalidTitle => 'Invitation no longer valid';

  @override
  String get privateInviteInvalidDescription =>
      'Ask the organizer for a new link.';

  @override
  String get privateInviteCancelledTitle => 'Event cancelled';

  @override
  String get privateInviteCancelledDescription =>
      'The organizer cancelled this event.';

  @override
  String get pendingJoinPrivateLabel => 'joining this private event';

  @override
  String get eventOrganizerTitle => 'Participants';

  @override
  String get eventOrganizerButton => 'Participants';

  @override
  String get eventRequestsTitle => 'Join requests';

  @override
  String get eventRequestsEmpty => 'No requests to decide';

  @override
  String get eventRequestsApprove => 'Approve';

  @override
  String get eventRequestsDecline => 'Decline';

  @override
  String eventRequestsApproved(String name) {
    return '$name approved';
  }

  @override
  String eventRequestsApprovedWaitlist(String name) {
    return '$name approved and put at the top of the waitlist';
  }

  @override
  String eventRequestsDeclined(String name) {
    return '$name declined';
  }

  @override
  String get eventRequestsClosed =>
      'This event started or was cancelled, so requests can no longer be decided.';

  @override
  String get eventRequestsLoadError => 'Requests did not load';

  @override
  String get eventRequestsRetry => 'Try again';

  @override
  String get eventActionScanQr => 'Scan QR code';

  @override
  String get eventInvite => 'Invite';

  @override
  String get inviteTitle => 'Invite people';

  @override
  String get inviteSearchLabel => 'Name';

  @override
  String get inviteSearchPlaceholder => 'Search by display name';

  @override
  String get inviteSearchHelper => 'Only the display name is searched.';

  @override
  String get inviteNobodyFound => 'Nobody found';

  @override
  String get inviteAlreadyGoing => 'Already going';

  @override
  String get inviteAlreadyInvited => 'Invited';

  @override
  String get inviteSend => 'Send invitations';

  @override
  String inviteSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count invitations',
      one: 'Send 1 invitation',
    );
    return '$_temp0';
  }

  @override
  String get inviteSent => 'Invitations sent';

  @override
  String inviteRemaining(int count, int limit) {
    return 'You can send $count more today (up to $limit a day).';
  }

  @override
  String inviteNoneLeft(int limit) {
    return 'You have sent all $limit invitations for today. Try again tomorrow.';
  }

  @override
  String inviteLimitReached(int limit) {
    return 'Up to $limit invitations a day.';
  }

  @override
  String get inviteRestricted => 'Inviting is paused';

  @override
  String inviteRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Until $dateString';
  }

  @override
  String get inviteErrorCooldown => 'Inviting is paused for now.';

  @override
  String get inviteErrorLimit => 'The daily limit of invitations is reached.';

  @override
  String get eventRosterTitle => 'Who is coming';

  @override
  String eventRosterCounts(int confirmed, int unconfirmed) {
    return '$confirmed confirmed · $unconfirmed unconfirmed';
  }

  @override
  String get eventRosterEmpty => 'Nobody has joined yet';

  @override
  String get eventRosterConfirmedCaption => 'Confirmed';

  @override
  String get eventRosterUnconfirmedCaption => 'Not confirmed';

  @override
  String get eventRosterLoadError => 'The list did not load';

  @override
  String get eventRosterRetry => 'Try again';

  @override
  String get eventReleaseAction => 'Release unconfirmed seats';

  @override
  String get eventReleaseTitle => 'Release unconfirmed seats?';

  @override
  String get eventReleaseDescription =>
      'People who have not confirmed leave the event and the seats go to the waitlist in order. They are told that their seat was released.';

  @override
  String get eventReleaseConfirm => 'Release';

  @override
  String get eventReleaseCancel => 'Keep them';

  @override
  String eventReleaseDone(int released) {
    String _temp0 = intl.Intl.pluralLogic(
      released,
      locale: localeName,
      other: '$released seats released',
      one: '1 seat released',
      zero: 'Nobody was released',
    );
    return '$_temp0';
  }

  @override
  String get eventReleaseNotYet => 'Releasing opens 2 hours before the start.';

  @override
  String get eventWaitlistTitle => 'Waitlist';

  @override
  String get eventWaitlistEmpty => 'The waitlist is empty';

  @override
  String get eventWaitlistPromote => 'Move to participants';

  @override
  String eventWaitlistPromoteTitle(String name) {
    return 'Move $name to participants?';
  }

  @override
  String get eventWaitlistPromoteDescription =>
      'They get a seat out of turn and are told about it.';

  @override
  String eventWaitlistPromoted(String name) {
    return '$name is now going';
  }

  @override
  String get eventWaitlistFull => 'There is no free seat to promote anyone.';

  @override
  String get eventWaitlistClosed =>
      'The event started, so nobody can be promoted.';

  @override
  String invitationFrom(String name) {
    return '$name invited you';
  }

  @override
  String get invitationDecline => 'Decline';

  @override
  String get invitationReport => 'Report';

  @override
  String invitationReported(String number) {
    return 'Report sent. Case $number';
  }

  @override
  String get invitationBlockSender => 'Block sender';

  @override
  String get invitationGone => 'This invitation is no longer active.';

  @override
  String eventPageChatEntryUnread(String count) {
    return 'Chat · $count';
  }

  @override
  String get eventCalendarAdd => 'Add to calendar';

  @override
  String get eventCalendarAdded => 'Added to your calendar';

  @override
  String get eventCalendarNotAdded =>
      'Not added to the calendar. If Kezin has no calendar access, allow it in your phone settings.';

  @override
  String get eventActionCheckOff => 'Who was there';

  @override
  String eventAttendanceMarked(int marked, int total) {
    return 'Marked $marked of $total';
  }

  @override
  String eventAttendanceCame(int came, int total) {
    return '$came of $total came';
  }

  @override
  String get eventAttendanceNotRecorded => 'Attendance not recorded';
}
