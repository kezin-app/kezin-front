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
  String get eventEditorLoadingTitle => 'Opening the editor';

  @override
  String get eventEditorContinueDraft => 'Continue draft';

  @override
  String get eventEditorNewEvent => 'New event';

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
  String get eventEditorCategoriesEmpty => 'No categories yet';

  @override
  String get eventEditorCategoriesFailed =>
      'The categories did not load. What you entered is saved.';

  @override
  String get eventEditorStartTime => 'Start time';

  @override
  String get eventEditorEndTime => 'End time';

  @override
  String get eventEditorTimezone => 'Almaty (UTC+5)';

  @override
  String get eventEditorCapacityLabel => 'Capacity';

  @override
  String get eventEditorCapacityHelper =>
      'At least 2: you and at least one participant';

  @override
  String get eventEditorJoinPolicyLabel => 'How participants join';

  @override
  String get eventEditorJoinOpen => 'Open';

  @override
  String get eventEditorJoinApproval => 'By request';

  @override
  String get eventEditorJoinOpenDescription =>
      'People join at once while there are seats';

  @override
  String get eventEditorJoinApprovalDescription =>
      'You approve every participant';

  @override
  String get eventEditorSectionWhen => 'When';

  @override
  String get eventEditorSectionWhere => 'Where';

  @override
  String get eventEditorSectionWho => 'Who can join';

  @override
  String get eventEditorSectionExtra => 'Extras';

  @override
  String get eventEditorJoinAdjusted =>
      'For public events for two you approve the participant yourself. The event will be reviewed before publication.';

  @override
  String get eventEditorLanguagesLabel => 'Event languages';

  @override
  String get eventEditorLanguageRu => 'Русский';

  @override
  String get eventEditorLanguageKk => 'Қазақша';

  @override
  String get eventEditorLanguageEn => 'English';

  @override
  String get eventEditorLanguageOther => 'Other';

  @override
  String get eventEditorRestrictionCheckbox => 'Participation restriction';

  @override
  String get eventEditorRestrictionDescription =>
      'Age from 18 or women / men only, with a justification';

  @override
  String get eventEditorAgeMinLabel => 'Minimum age';

  @override
  String get eventEditorAgeMaxLabel => 'Maximum age (optional)';

  @override
  String get eventEditorJustificationLabel => 'Why the restriction';

  @override
  String get eventEditorJustificationPlaceholder => 'Choose from the list';

  @override
  String get eventEditorJustificationComfort =>
      'Comfort and trust within the group';

  @override
  String get eventEditorJustificationAge => 'An age-appropriate activity';

  @override
  String get eventEditorJustificationVenue => 'A venue or legal requirement';

  @override
  String get eventEditorSkillLabel => 'Skill level';

  @override
  String get eventEditorSkillPlaceholder => 'Not set';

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
      'For example, trainers and water';

  @override
  String eventEditorErrorLength(int min, int max) {
    return 'From $min to $max characters';
  }

  @override
  String get eventEditorErrorStartInPast => 'This time has already passed';

  @override
  String get eventEditorErrorEndBeforeStart =>
      'The end must be later than the start';

  @override
  String get eventEditorErrorCapacity => 'At least 2 people: you and one more';

  @override
  String get eventEditorErrorAgeBelowAdult => 'The minimum is 18';

  @override
  String get eventEditorErrorAgeRange =>
      'The maximum cannot be below the minimum';

  @override
  String get eventEditorErrorJustification =>
      'Choose a justification: the event cannot be published without it';

  @override
  String get eventEditorErrorRestrictionEmpty =>
      'Choose who can join or remove the restriction';

  @override
  String get eventPlaceTitle => 'Event location';

  @override
  String get eventPlaceEnterAddress => 'Enter address';

  @override
  String get eventPlaceSearchLabel => 'Place name';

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
  String get eventPlaceAllCategories => 'All';

  @override
  String get eventPlaceGroupNatureHint => 'Mountains, trails, parks, lakes';

  @override
  String get eventPlaceGroupVenuesHint => 'Cafés, anticafés, studios, halls';

  @override
  String eventPlaceFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places found',
      one: '1 place found',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceNotInCatalog =>
      'Can\'t find the place? Tap “Enter address”: the event will show the address without a place card.';

  @override
  String get eventPlaceEmptyCategoryDescription =>
      'Choose “All” or enter an address.';

  @override
  String get eventPlaceCatalogErrorTitle => 'The place catalog did not load';

  @override
  String get eventPlaceCatalogErrorDescription =>
      'Check your connection and try again. You can enter an address with the button below.';

  @override
  String eventPlaceMeetupsHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meetups here',
      one: '1 meetup here',
      zero: 'No meetups yet',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceAddressTitle => 'Event address';

  @override
  String get eventPlacePopularTitle => 'Popular places';

  @override
  String get eventPlaceBrowseEmptyDescription => 'Try another name.';

  @override
  String get eventPlaceBrowseEmptyCategoryDescription =>
      'Choose “All” or another category.';

  @override
  String get eventPlaceBrowseErrorDescription =>
      'Check your connection and try again.';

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
  String get eventPlaceAccessRules => 'Access rules';

  @override
  String get eventPlaceSeason => 'Season';

  @override
  String get eventPlaceEntry => 'Entry';

  @override
  String get eventPlacePass => 'Pass';

  @override
  String get eventPlacePassNeeded => 'Required';

  @override
  String get eventPlacePassNotNeeded => 'Not required';

  @override
  String get eventPlaceCreateHere => 'Create an event here';

  @override
  String get eventPlaceEventsTitle => 'Upcoming meetups here';

  @override
  String get eventPlaceEventWaitlist => 'Waitlist';

  @override
  String eventPlaceEventWaitlistPosition(int position) {
    return 'Waitlist: #$position';
  }

  @override
  String eventPlaceEventOrganizerStats(int count, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
    );
    return '$_temp0 · attendance $rate';
  }

  @override
  String get eventPlacePageErrorTitle => 'The place did not load';

  @override
  String get eventPlacePageErrorDescription => 'Try again in a moment.';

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
  String get eventEditorLocationNoPoint => 'The map point is not set yet';

  @override
  String get eventEditorMeetingPointLabel => 'Meeting point';

  @override
  String get eventEditorPhotosLabel => 'Photos';

  @override
  String get eventEditorPhotosAdd => 'Add photo';

  @override
  String get eventEditorPhotosAltLabel => 'Photo description';

  @override
  String get eventEditorPhotosAltHelper =>
      'Optional · one description for all photos';

  @override
  String get eventEditorPhotoRemove => 'Remove photo';

  @override
  String get eventEditorPhotoTooLarge => 'The file is over 10 MB';

  @override
  String get eventEditorPhotoUnsupported =>
      'Only JPEG, PNG and HEIC are accepted';

  @override
  String get eventEditorPhotoUnreadable =>
      'The photo was not accepted and will not be added';

  @override
  String get eventEditorPublish => 'Publish';

  @override
  String get eventEditorRestrictedTitle => 'You cannot publish events now';

  @override
  String get eventEditorRestrictedDescription =>
      'Organizing events is restricted on your account. The draft is saved.';

  @override
  String get eventEditorRestrictedAppeal => 'Appeal';

  @override
  String get eventEditorRestrictedClose => 'Close';

  @override
  String get eventEditorProhibitedTitle => 'Rule P19';

  @override
  String get eventEditorProhibitedDescription =>
      'Kezin is not for dating or meetups with intimate purposes. Change the description to continue.';

  @override
  String get eventEditorPhotoInvalid =>
      'A photo was not accepted. Remove it and add it again.';

  @override
  String get eventEditorErrorPointMissing =>
      'Choose an address from the search to set the map point';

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
  String get eventEditNoticeTitle => 'Save the changes?';

  @override
  String eventEditNoticeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participants and people on the waitlist will be notified of the changes.',
      one:
          '$count participant and people on the waitlist will be notified of the changes.',
      zero: 'People who joined and people on the waitlist will be notified of the changes.',
    );
    return '$_temp0 Confirmations will be reset, and for 24 hours people can leave without consequences.';
  }

  @override
  String get eventEditNoticeConfirm => 'Save and notify';

  @override
  String get eventEditErrorCapacity =>
      'The capacity cannot be less than the number of people who joined.';

  @override
  String get eventEditErrorRestriction =>
      'A restriction cannot be added once people joined. Cancel the event and create it again.';

  @override
  String get eventEditErrorNotEditable =>
      'This event can no longer be changed.';

  @override
  String get eventEditLoadErrorTitle => 'The event did not load';

  @override
  String get eventEditLoadRetry => 'Retry';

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

  @override
  String get eventEditorCancel => 'Cancel';

  @override
  String get eventEditorDone => 'Done';

  @override
  String get eventEditorAdd => 'Add';

  @override
  String get eventEditorChange => 'Change';

  @override
  String eventEditorEditBlock(String block) {
    return 'Edit: $block';
  }

  @override
  String eventEditorAddBlock(String block) {
    return 'Add: $block';
  }

  @override
  String eventEditorRemaining(int count) {
    return 'Left to fill in: $count';
  }

  @override
  String eventEditorErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors on the page',
      one: '$count error on the page',
    );
    return '$_temp0';
  }

  @override
  String get eventEditorErrorsMessage =>
      'Fix the blocks below. The draft is saved.';

  @override
  String get eventEditorDraftOfferTitle => 'Continue the draft?';

  @override
  String eventEditorDraftOfferSummary(String title, String savedAt) {
    return '“$title” · saved $savedAt. You can continue it or start a new event.';
  }

  @override
  String get eventEditorDraftOfferHint =>
      'You can continue it or start a new event.';

  @override
  String get eventEditorDraftRestored => 'Draft restored';

  @override
  String get eventEditorStartOver => 'Start over';

  @override
  String get eventEditorDeleteDraftTitle => 'Delete the draft?';

  @override
  String get eventEditorDeleteDraftDescription =>
      'The draft and its photos will be deleted and cannot be restored. Published events are not affected.';

  @override
  String get eventEditorDeleteDraftConfirm => 'Delete draft';

  @override
  String get eventEditorOfflineTitle => 'No network';

  @override
  String get eventEditorOfflineMessage =>
      'The draft is kept on this device and will be sent when the internet is back. Publishing is not available yet.';

  @override
  String get eventEditorPublishFailed =>
      'Could not publish. The draft is saved';

  @override
  String get eventEditorSaveFailed => 'Could not save the changes';

  @override
  String get eventEditorProhibitedOpenRule => 'Open the rule';

  @override
  String get eventEditorReviewTitle => 'This event will be reviewed';

  @override
  String get eventEditorReviewMessage =>
      'Events for two and events with a gender restriction are always reviewed by a moderator before publication, usually within 2 hours.';

  @override
  String get eventEditorDuplicatedTitle =>
      'Everything is copied except the dates';

  @override
  String get eventEditorDuplicatedMessage =>
      'Participants, the chat and records are not copied. Set a new date and time.';

  @override
  String get eventEditorPublishedTitle => 'Event published';

  @override
  String get eventEditorPublishedPrivate =>
      'A private event is visible by link. Share it with the people you want to invite.';

  @override
  String get eventEditorPublishedPublic =>
      'The event is visible in the feed and in search.';

  @override
  String get eventEditorOpenEvent => 'Open the event';

  @override
  String get eventEditorShare => 'Share';

  @override
  String get eventEditorUnderReviewTitle => 'Sent for review';

  @override
  String get eventEditorUnderReviewMessage =>
      'A decision usually takes up to 2 hours (09:00–23:00), 24 hours at most. We will notify you when the event appears in the feed.';

  @override
  String get eventEditorToEvent => 'To the event';

  @override
  String get eventEditorToHome => 'To the home page';

  @override
  String eventEditorSavedNotified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved. $count people notified',
      one: 'Saved. $count person notified',
    );
    return '$_temp0';
  }

  @override
  String get eventEditLateTitle => 'Less than 2 hours to the start';

  @override
  String get eventEditLateDescription =>
      'Participants have already confirmed. If half of them leave after the change, the edit counts as a cancellation of the event.';

  @override
  String get eventEditLateConfirm => 'Save anyway';

  @override
  String get eventEditCapacityTitle => 'The capacity cannot be reduced';

  @override
  String eventEditCapacityMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people have joined. Enter $count or more.',
      one: '$count person has joined. Enter $count or more.',
    );
    return '$_temp0';
  }

  @override
  String eventEditorErrorCapacityJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people have joined: not less than $count',
      one: '$count person has joined: not less than $count',
    );
    return '$_temp0';
  }

  @override
  String get eventEditRestrictionLockedLabel => 'Restriction';

  @override
  String get eventEditRestrictionLockedValue => 'No restrictions';

  @override
  String get eventEditRestrictionLockedHelper =>
      'It cannot be added after people joined. Cancel the event and create a new one.';

  @override
  String get eventEditorTitlePlaceholder => 'Event title';

  @override
  String get eventEditorCategoryMissing => 'No category chosen';

  @override
  String get eventEditorTypeMissing => 'No type chosen';

  @override
  String eventEditorErrorMin(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'At least $min characters',
      one: 'At least $min character',
    );
    return '$_temp0';
  }

  @override
  String get eventEditorErrorCategory => 'Choose a category';

  @override
  String get eventEditorErrorType => 'Choose the type';

  @override
  String get eventEditorTypeLocked =>
      'The event type cannot be changed after publication';

  @override
  String get eventEditorWhenPlaceholder => 'When we meet';

  @override
  String get eventEditorWherePlaceholder => 'Where we meet';

  @override
  String get eventEditorPeoplePlaceholder => 'How many people and how to join';

  @override
  String get eventEditorExtrasPlaceholder => 'Restriction, level, equipment';

  @override
  String get eventEditorErrorWhen => 'Set the date and time';

  @override
  String get eventEditorErrorWhere => 'Choose a place or enter an address';

  @override
  String eventEditorWhenValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String eventEditorPeopleValue(int count, String policy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count people',
      one: 'Up to $count person',
    );
    return '$_temp0 · $policy';
  }

  @override
  String get eventEditorPolicyOpenShort => 'open joining';

  @override
  String get eventEditorPolicyApprovalShort => 'joining by request';

  @override
  String eventEditorExtrasEquipment(String equipment) {
    return 'Equipment: $equipment';
  }

  @override
  String eventEditorExtrasRestriction(String restriction) {
    return 'Restriction: $restriction';
  }

  @override
  String eventEditorExtrasCost(int amount) {
    return 'Costs outside Kezin: $amount ₸';
  }

  @override
  String get eventEditorAboutPlaceholder =>
      'Tell what you will do and who the event suits';

  @override
  String get eventEditorPhotosOptional => 'Optional · up to 5 photos';

  @override
  String get eventEditorPhotosPrompt => 'Add photos of the event';

  @override
  String get eventEditorPhotosChoose => 'Choose photos';

  @override
  String get eventEditorPhotosRequirements =>
      'Up to 5 photos · JPEG, PNG, HEIC · up to 10 MB';

  @override
  String get eventEditorSheetHeaderTitle => 'Title and type';

  @override
  String get eventEditorTypeLabel => 'Event type';

  @override
  String get eventEditorErrorTypeSheet => 'Choose the event type';

  @override
  String get eventEditorTypeLockedSheet =>
      'Cannot be changed after publication';

  @override
  String get eventEditorCategoryMore => 'More';

  @override
  String get eventEditorStart => 'Start';

  @override
  String get eventEditorEnd => 'End';

  @override
  String get eventEditorDateLabel => 'Date';

  @override
  String get eventEditorTimeLabel => 'Time';

  @override
  String get eventEditorDatePlaceholder => 'DD.MM';

  @override
  String get eventEditorTimePlaceholder => 'HH:MM';

  @override
  String get eventEditorDateExample => 'For example, 14.12';

  @override
  String get eventEditorEndAfterStart => 'Filled in after the start';

  @override
  String get eventEditorSameDay => 'The same day';

  @override
  String eventEditorToday(String date) {
    return 'Today, $date';
  }

  @override
  String get eventEditorWhenCaption =>
      'Almaty time · type the date and time or choose them with the icon';

  @override
  String get eventEditorSoonTitle => 'The event starts in less than an hour';

  @override
  String get eventEditorSoonMessage =>
      'Participants will not get the 24-hour reminder. You can still publish.';

  @override
  String eventEditorPlaceClosedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'on Monday',
        'tue': 'on Tuesday',
        'wed': 'on Wednesday',
        'thu': 'on Thursday',
        'fri': 'on Friday',
        'sat': 'on Saturday',
        'other': 'on Sunday',
      },
    );
    return '$place is open $hours $_temp0, the event is at $time. You can publish if you have an agreement with the venue.';
  }

  @override
  String eventEditorPlaceClosedDayMessage(String place, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'on Monday',
        'tue': 'on Tuesday',
        'wed': 'on Wednesday',
        'thu': 'on Thursday',
        'fri': 'on Friday',
        'sat': 'on Saturday',
        'other': 'on Sunday',
      },
    );
    return '$place is closed $_temp0. You can publish if you have an agreement with the venue.';
  }

  @override
  String get eventEditorHoursChangedTitle =>
      'The hours of the place have changed';

  @override
  String eventEditorHoursChangedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'on Monday',
        'tue': 'on Tuesday',
        'wed': 'on Wednesday',
        'thu': 'on Thursday',
        'fri': 'on Friday',
        'sat': 'on Saturday',
        'other': 'on Sunday',
      },
    );
    return '$place is now open $hours $_temp0, your event is at $time. The address is kept: change the time or the place.';
  }

  @override
  String eventEditorHoursChangedDayMessage(String place, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'on Monday',
        'tue': 'on Tuesday',
        'wed': 'on Wednesday',
        'thu': 'on Thursday',
        'fri': 'on Friday',
        'sat': 'on Saturday',
        'other': 'on Sunday',
      },
    );
    return '$place is now closed $_temp0. The address is kept: change the time or the place.';
  }

  @override
  String get eventEditorDatePickerTitle => 'Choose a date';

  @override
  String get eventEditorDatePickerConfirm => 'Choose the date';

  @override
  String get eventEditorJoinOpenUnavailable =>
      'Not available for events for two';

  @override
  String get eventEditorJoinAdjustedTitle => 'Joining by request only';

  @override
  String get eventEditorLanguagesHelper =>
      'We filled in the app language. You can change it';

  @override
  String get eventEditorErrorLanguages => 'Choose at least one language';

  @override
  String get eventEditorWhereHint => 'Popular places of Almaty or any address';

  @override
  String get eventEditorWherePopular => 'Choose from popular places';

  @override
  String get eventEditorWhereAddress => 'Enter an address';

  @override
  String get eventEditorWhereChange => 'Change the place';

  @override
  String get eventEditorMeetingPointPlaceholder =>
      'For example, the car park at Medeu';

  @override
  String get eventEditorMeetingPointHelper =>
      'Optional. Where we gather before the start';

  @override
  String get eventEditorPhotosAltPlaceholder =>
      'For example: a group by a stream on the trail';

  @override
  String eventEditorPhotoName(int index) {
    return 'Photo $index';
  }

  @override
  String eventEditorPhotoSize(String size) {
    return '$size MB';
  }

  @override
  String get eventEditorPhotoUploadingStatus => 'Uploading…';

  @override
  String get eventEditorPhotoFailedStatus => 'Could not upload: try again';

  @override
  String get eventEditorPhotoFailedMessage => 'Could not upload the attachment';

  @override
  String get eventEditorPhotoMenuTitle => 'Event photos';

  @override
  String get eventEditorPhotoTake => 'Take a photo';

  @override
  String get eventEditorPhotoGallery => 'Choose from the gallery';

  @override
  String get eventEditorPhotoDelete => 'Delete photo';

  @override
  String get eventEditorCameraAccessTitle => 'Allow Kezin to use the camera?';

  @override
  String get eventEditorCameraAccessMessage =>
      'The camera is needed to take a photo of the place of the event.';

  @override
  String get eventEditorPhotosAccessTitle => 'Allow Kezin to access photos?';

  @override
  String get eventEditorPhotosAccessMessage =>
      'Photos are needed to add them to the event. Kezin sees only the photos you choose.';

  @override
  String get eventEditorAllow => 'Allow';

  @override
  String get eventEditorNotNow => 'Not now';

  @override
  String get eventEditorCameraDenied => 'No access to the camera';

  @override
  String get eventEditorPhotosDenied => 'No access to photos';

  @override
  String get eventEditorAccessDeniedMessage =>
      'Allow access in the device settings. The draft is saved.';

  @override
  String get eventEditorOpenSettings => 'Open settings';

  @override
  String get eventEditorRestrictionWho => 'Who can join';

  @override
  String get eventEditorRestrictionWomen => 'Women only';

  @override
  String get eventEditorRestrictionMen => 'Men only';

  @override
  String get eventEditorRestrictionAge => 'By age';

  @override
  String eventEditorRestrictionAgeRange(int min, int max) {
    return 'From $min to $max years old';
  }

  @override
  String eventEditorRestrictionAgeFrom(int min) {
    return 'From $min years old';
  }

  @override
  String get eventEditorEquipmentHelper => 'What to bring';

  @override
  String get eventEditorCostCheckbox => 'Costs outside Kezin';

  @override
  String get eventEditorCostDescription =>
      'For example, tickets or rent. Kezin charges nothing';

  @override
  String get eventEditorCostAmountLabel => 'Amount, ₸';

  @override
  String get eventEditorCostAmountHelper => 'Per person';

  @override
  String get eventEditorErrorCostAmount => 'Enter the amount';

  @override
  String get eventEditorCostCoversLabel => 'What it covers';

  @override
  String get eventEditorCostCoversPlaceholder =>
      'For example: park entry and transfer';

  @override
  String get eventEditorErrorCostCovers => 'Say what the amount includes';

  @override
  String get eventEditorCostHowPaidLabel => 'How it is paid';

  @override
  String get eventEditorCostHowPaidOnSite => 'To the organizer on site';

  @override
  String get eventEditorCostHowPaidTransfer => 'By transfer to the organizer';

  @override
  String get eventEditorCostHowPaidVenue => 'On site, everyone for themselves';

  @override
  String get eventEditorCostNotice =>
      'The costs are shown on the event card. Payment happens outside Kezin.';

  @override
  String get eventEditorRuleText =>
      'Rule P19 of the Community Rules: events with a sexual purpose and dating events are prohibited. The title and description of an event must not invite to them.';

  @override
  String get eventEditorRuleClose => 'Got it';

  @override
  String get eventEditorCategoriesTitle => 'Category';

  @override
  String get pendingActionCreateEvent => 'creating an event';

  @override
  String get eventActionEditDescription => 'Title, time, place and description';

  @override
  String get eventActionDuplicateDescription =>
      'A new event with the same details';

  @override
  String get eventActionInviteLinkDescription => 'Create, copy or revoke it';

  @override
  String get eventCancelActionDescription => 'Participants get a notification';

  @override
  String get eventRequestsTab => 'Requests';

  @override
  String get eventRosterTab => 'Participants';

  @override
  String get eventWaitlistTab => 'Waitlist';
}
