// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAttendanceLocalizationsEn extends ClientAttendanceLocalizations {
  ClientAttendanceLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get eventQrTitle => 'Event QR code';

  @override
  String get eventQrHint =>
      'Show this code to participants at the meeting point.';

  @override
  String eventQrMarked(int marked, int total) {
    return 'Marked $marked of $total';
  }

  @override
  String eventQrWindow(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String toString = toDateFormat.format(to);

    return 'The code works from $fromString to $toString.';
  }

  @override
  String get eventQrMarkManually => 'Mark manually';

  @override
  String get eventQrNotYetValid => 'The code is not active yet.';

  @override
  String get eventQrExpired => 'The code is no longer active.';

  @override
  String get eventQrLoadingTitle => 'Loading the code';

  @override
  String get eventQrLoadingDescription => 'Just a moment.';

  @override
  String get eventQrUnavailableTitle => 'The code is not available';

  @override
  String get eventQrUnavailableDescription =>
      'A QR code is shown only to the Organizer of a published event that has not been cancelled.';

  @override
  String get eventQrOfflineTitle => 'No connection';

  @override
  String get eventQrOfflineDescription =>
      'Connect to the internet to show the code.';

  @override
  String get eventQrErrorTitle => 'Could not load the code';

  @override
  String get eventQrRetry => 'Try again';

  @override
  String get eventQrBack => 'Back';

  @override
  String get scannerTitle => 'Scan QR code';

  @override
  String get scannerHint => 'Point the camera at the Organizer\'s QR code';

  @override
  String get scannerChecking => 'Recording your attendance…';

  @override
  String get scannerDoneTitle => 'You\'re marked as present';

  @override
  String get scannerDoneDescription =>
      'Your attendance at this meeting is recorded.';

  @override
  String get scannerDone => 'Done';

  @override
  String get scannerAlreadyTitle => 'Already recorded';

  @override
  String get scannerAlreadyDescription =>
      'Your attendance is already recorded. Nothing was added twice.';

  @override
  String get scannerQueuedTitle => 'Will be sent when online';

  @override
  String get scannerQueuedDescription =>
      'The scan is saved on this phone and will be sent when the connection is back, while the code is still valid.';

  @override
  String get scannerOtherEventTitle => 'This code belongs to another event';

  @override
  String get scannerOtherEventDescription =>
      'Open the page of the event you came to and scan its code.';

  @override
  String get scannerNotYetValidTitle => 'The code is not active yet';

  @override
  String get scannerExpiredTitle => 'The code is no longer active';

  @override
  String get scannerWindowDescription =>
      'The code works from 1 hour before the start until 2 hours after the end. The Organizer can mark you present instead.';

  @override
  String get scannerInvalidTitle => 'This is not a Kezin code';

  @override
  String get scannerInvalidDescription =>
      'Scan the QR code the Organizer shows in the Kezin app.';

  @override
  String get scannerOrganizerTitle => 'You are the Organizer';

  @override
  String get scannerOrganizerDescription =>
      'Your attendance is recorded automatically when the event starts.';

  @override
  String get scannerNotJoinableTitle => 'You cannot join with this code';

  @override
  String get scannerJoinStartedDescription =>
      'The event has already started, so joining from the scanner is closed. The Organizer can mark you present.';

  @override
  String get scannerJoinApprovalDescription =>
      'This event needs the Organizer\'s approval. Send a join request from the event page.';

  @override
  String get scannerJoinRestrictionDescription =>
      'This event is not open to your profile.';

  @override
  String get scannerJoinInvitationDescription =>
      'This is a private event. You can join it only by invitation.';

  @override
  String get scannerJoinFullDescription => 'The event is full.';

  @override
  String get scannerJoinGenderDescription =>
      'Add your gender in the join form on the event page, then scan again.';

  @override
  String get scannerUnavailableTitle => 'Check-in is not available';

  @override
  String get scannerUnavailableDescription =>
      'The code cannot be used for this event now. The Organizer can mark you present.';

  @override
  String get scannerErrorTitle => 'Could not record your attendance';

  @override
  String get scannerScanAgain => 'Scan again';

  @override
  String get scannerBack => 'Back';

  @override
  String get scannerPermissionTitle => 'Camera access is off';

  @override
  String get scannerPermissionDescription =>
      'Allow the camera in the phone settings to scan the code. Or ask the Organizer to mark you present.';

  @override
  String get scannerOpenSettings => 'Open settings';

  @override
  String get scannerJoinOfferTitle => 'You are not a participant yet';

  @override
  String get scannerJoinOfferDescription =>
      'Join this event and mark your attendance in one step.';

  @override
  String get scannerJoinAndCheckIn => 'Join and check in';

  @override
  String get scannerCancel => 'Cancel';

  @override
  String get scannerJoinedTitle => 'You joined and are marked as present';

  @override
  String get scannerJoinedDescription =>
      'You are a participant now and your attendance is recorded.';

  @override
  String get checkOffTitle => 'Who was there';

  @override
  String get checkOffOrganizer => 'Organizer';

  @override
  String checkOffMarked(int marked, int total) {
    return 'Marked $marked of $total';
  }

  @override
  String checkOffCame(int came, int total) {
    return '$came of $total came';
  }

  @override
  String get checkOffNotRecorded => 'Attendance not recorded';

  @override
  String get checkOffReadOnlyHint =>
      'Changes are closed. To correct attendance, contact moderation.';

  @override
  String get checkOffDone => 'Done';

  @override
  String get checkOffRemoveQrTitle => 'Remove the QR mark?';

  @override
  String get checkOffRemoveQrDescription =>
      'This person marked themselves present by scanning the code. Removing the mark deletes their attendance record.';

  @override
  String get checkOffRemoveQrConfirm => 'Remove mark';

  @override
  String get checkOffRemoveQrCancel => 'Keep';

  @override
  String get checkOffLoadingTitle => 'Loading the list';

  @override
  String get checkOffLoadingDescription => 'Just a moment.';

  @override
  String get checkOffNotOpenTitle => 'Not open yet';

  @override
  String get checkOffNotOpenDescription =>
      'You can mark who came once the event starts.';

  @override
  String get checkOffUnavailableTitle => 'The list is not available';

  @override
  String get checkOffUnavailableDescription =>
      'Attendance is shown only to the Organizer of an event that has not been cancelled.';

  @override
  String get checkOffOfflineTitle => 'No connection';

  @override
  String get checkOffOfflineDescription =>
      'Connect to the internet to see who came.';

  @override
  String get checkOffErrorTitle => 'Could not load the list';

  @override
  String get checkOffRetry => 'Try again';

  @override
  String get checkOffBack => 'Back';
}
