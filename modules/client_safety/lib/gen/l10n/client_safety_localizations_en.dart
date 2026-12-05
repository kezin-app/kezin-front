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

  @override
  String get safetyLoadingTitle => 'Loading';

  @override
  String get safetyErrorTitle => 'This did not load';

  @override
  String get caseTitle => 'Your report';

  @override
  String caseNumber(String number) {
    return 'Case $number';
  }

  @override
  String caseDeadline(String date) {
    return 'Reply by $date';
  }

  @override
  String get caseTimeline => 'Progress';

  @override
  String get caseReply => 'Reply';

  @override
  String get caseAppeal => 'Appeal';

  @override
  String get caseStatusReceived => 'Received';

  @override
  String get caseStatusInReview => 'In review';

  @override
  String get caseStatusAnswered => 'Answered';

  @override
  String get caseStatusAppealed => 'Appealed';

  @override
  String get caseStatusClosed => 'Closed';

  @override
  String get caseStatusOther => 'Updated';

  @override
  String get caseOutcomeActionTaken => 'Action taken';

  @override
  String get caseOutcomeNoViolation => 'No violation found';

  @override
  String get appealOutcomeUpheld => 'Appeal upheld';

  @override
  String get appealOutcomeRejected => 'Appeal rejected';

  @override
  String get appealOutcomeResolved => 'Appeal resolved';

  @override
  String get decisionTitle => 'Decision about you';

  @override
  String get decisionRule => 'Rule';

  @override
  String get decisionFacts => 'What it relies on';

  @override
  String decisionDecidedOn(String date) {
    return 'Decided on $date';
  }

  @override
  String decisionEndsOn(String date) {
    return 'Lasts until $date';
  }

  @override
  String decisionAppealUntil(String date) {
    return 'You can appeal until $date.';
  }

  @override
  String get appealTitle => 'Appeal';

  @override
  String get appealIntro =>
      'A person will review this decision again. You may add context.';

  @override
  String get appealTextLabel => 'Context (optional)';

  @override
  String get appealTextHelper =>
      'If you add text, write 20 to 1000 characters.';

  @override
  String get appealSubmit => 'Send appeal';

  @override
  String get appealSentTitle => 'Appeal sent';

  @override
  String get appealSentBody =>
      'A person will review it and you will see the outcome with reasons in My requests.';

  @override
  String get appealErrorWindowClosed => 'The time to appeal has passed.';

  @override
  String get appealErrorAlreadyFiled => 'You already appealed this.';

  @override
  String get appealErrorNotAllowed => 'This cannot be appealed.';

  @override
  String get appealErrorOffline => 'No connection. The appeal was not sent.';

  @override
  String get caseOpenReply => 'Open reply';

  @override
  String get blockScreenTitle => 'Block';

  @override
  String get blockConfirmTitle => 'Block this person?';

  @override
  String get blockEffects =>
      'They will not see your events, open your event links, join them, invite you or message you. Their messages are hidden for you. They are not told.';

  @override
  String get blockConfirm => 'Block';

  @override
  String get blockedTitle => 'Person blocked';

  @override
  String get blockedBody =>
      'They no longer reach you or your events. You can unblock them in Settings.';

  @override
  String get blockAlsoReport => 'Also report';

  @override
  String blockSnackbar(String name) {
    return '$name is blocked';
  }

  @override
  String get blockUndo => 'Undo';

  @override
  String get blockErrorNotAllowed => 'This person cannot be blocked.';

  @override
  String get blockErrorSelf => 'You cannot block yourself.';

  @override
  String get blockErrorNotFound => 'This person is no longer available.';

  @override
  String get blockErrorOffline => 'No connection. Blocking needs the network.';

  @override
  String get blockErrorGeneric => 'This did not work. Try again.';

  @override
  String get blockedUsersTitle => 'Blocked users';

  @override
  String get blockedUsersEmptyTitle => 'No blocked users';

  @override
  String get blockedUsersEmptyDescription =>
      'People you block will appear here.';

  @override
  String get blockedUsersUnblock => 'Unblock';

  @override
  String get reportFormAlsoBlock => 'Also block this user';

  @override
  String get reportSentBlocked => 'The person is blocked too.';

  @override
  String get automatedDecisionTitle => 'Automatic restriction';

  @override
  String automatedDecisionAppliedOn(String date) {
    return 'Applied on $date';
  }

  @override
  String automatedDecisionLiftedOn(String date) {
    return 'Lifted on $date';
  }

  @override
  String get automatedDecisionWhatChanged => 'What changed';

  @override
  String get automatedDecisionWhy => 'Why';

  @override
  String get automatedDecisionHowToLift => 'How it is lifted';

  @override
  String get automatedDecisionAppeal => 'Your appeal';

  @override
  String get automatedDecisionReviewNote =>
      'A person reviews an appeal within 3 working days.';

  @override
  String get automatedDecisionOpenAppeal => 'Open appeal';

  @override
  String get appealAutomatedIntro =>
      'A person will review this automatic decision within 3 working days. You may add context.';

  @override
  String get reportFormDepicted =>
      'I am the person in this photo and object to it';

  @override
  String get reportFormDepictedDescription =>
      'The photo is hidden for everyone while a moderator reviews it.';

  @override
  String get reportSentPhotoHidden =>
      'The photo is hidden for everyone until the review ends.';
}
