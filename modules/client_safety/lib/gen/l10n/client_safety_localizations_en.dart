// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_safety_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientSafetyLocalizationsEn extends ClientSafetyLocalizations {
  ClientSafetyLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get reportFormTitle => 'Report';

  @override
  String get reportFormReasonsTitle => 'What happened?';

  @override
  String reportFormSubjectEvent(String name) {
    return 'Event: $name';
  }

  @override
  String reportFormSubjectUser(String name) {
    return 'Person: $name';
  }

  @override
  String get reportFormSubjectPlatform => 'Kezin';

  @override
  String get reportFormCommentLabel => 'Comment';

  @override
  String get reportFormCommentHelper =>
      'Describe what happened: 20 to 1000 characters.';

  @override
  String get reportFormCommentTooShort => 'Write at least 20 characters.';

  @override
  String get reportFormScreenshots => 'Add screenshots, up to 3';

  @override
  String reportFormScreenshotRemove(int index) {
    return 'Remove screenshot $index';
  }

  @override
  String get reportFormOffline => 'This happened at an offline meetup';

  @override
  String get reportFormOfflineDate => 'Date of the meetup';

  @override
  String get reportFormOfflineDateConfirm => 'Choose';

  @override
  String get reportFormContact => 'Kezin may contact me';

  @override
  String get reportFormNoteDefault => 'Do not add extra personal data.';

  @override
  String get reportFormNoteOffline =>
      'If this happened at an offline meetup, the other person may guess who reported it.';

  @override
  String get reportFormEmergencyTitle => 'If you are in danger now, call 112.';

  @override
  String get reportFormEmergencyAction => 'Call 112';

  @override
  String get reportFormSubmit => 'Send report';

  @override
  String get reportFormCancel => 'Cancel';

  @override
  String get reportFormLoadingTitle => 'Loading the form';

  @override
  String get reportFormLoadingDescription => 'One moment.';

  @override
  String get reportFormErrorTitle => 'The form did not open';

  @override
  String get reportFormOfflineTitle => 'No connection';

  @override
  String get reportFormRetry => 'Retry';

  @override
  String get reportFormErrorOwnContent => 'You cannot report your own content.';

  @override
  String get reportFormErrorTargetNotFound =>
      'This is no longer available, so it cannot be reported.';

  @override
  String get reportFormErrorCategory =>
      'This reason does not fit what you are reporting. Choose another.';

  @override
  String get reportFormErrorGeneric => 'The report was not sent. Try again.';

  @override
  String get reportFormQueued =>
      'No connection. The report is saved and will be sent when you are back online.';

  @override
  String get reportSentTitle => 'Report sent';

  @override
  String get reportSentBody => 'A moderator will look at it and answer you.';

  @override
  String reportSentDetails(String number, String date) {
    return 'Case $number - reply by $date';
  }

  @override
  String get reportSentExistingTitle => 'You already reported this';

  @override
  String get reportSentExistingBody =>
      'We have your earlier report, so no new case was created.';

  @override
  String get reportSentDone => 'Done';

  @override
  String reportQueuedSentSnackbar(String number) {
    return 'Your report was received. Case $number.';
  }

  @override
  String get guestComplaintTitle => 'Report';

  @override
  String get guestComplaintIntro =>
      'You can report without signing in. Write the details here, or send an e-mail.';

  @override
  String guestComplaintWrite(String email) {
    return 'Write to $email';
  }

  @override
  String get guestComplaintEmailLabel => 'Your e-mail for the reply';

  @override
  String get guestComplaintEmailInvalid => 'Enter a valid e-mail address.';

  @override
  String get guestComplaintSubmit => 'Send complaint';

  @override
  String get guestComplaintOffline =>
      'No connection. The complaint was not sent. Try again when you are online.';

  @override
  String get guestComplaintSentTitle => 'Complaint registered';

  @override
  String guestComplaintSentBody(String email) {
    return 'The reply with the case number will come to $email.';
  }
}
