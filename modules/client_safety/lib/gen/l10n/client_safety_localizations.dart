// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_safety_localizations_en.dart';
import 'client_safety_localizations_kk.dart';
import 'client_safety_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientSafetyLocalizations
/// returned by `ClientSafetyLocalizations.of(context)`.
///
/// Applications need to include `ClientSafetyLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_safety_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientSafetyLocalizations.localizationsDelegates,
///   supportedLocales: ClientSafetyLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ClientSafetyLocalizations.supportedLocales
/// property.
abstract class ClientSafetyLocalizations {
  ClientSafetyLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientSafetyLocalizations of(BuildContext context) {
    return Localizations.of<ClientSafetyLocalizations>(
      context,
      ClientSafetyLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientSafetyLocalizations> delegate =
      _ClientSafetyLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @reportFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportFormTitle;

  /// No description provided for @reportFormReasonsTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get reportFormReasonsTitle;

  /// No description provided for @reportFormSubjectEvent.
  ///
  /// In en, this message translates to:
  /// **'Event: {name}'**
  String reportFormSubjectEvent(String name);

  /// No description provided for @reportFormSubjectUser.
  ///
  /// In en, this message translates to:
  /// **'Person: {name}'**
  String reportFormSubjectUser(String name);

  /// No description provided for @reportFormSubjectPlatform.
  ///
  /// In en, this message translates to:
  /// **'Kezin'**
  String get reportFormSubjectPlatform;

  /// No description provided for @reportFormCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get reportFormCommentLabel;

  /// No description provided for @reportFormCommentHelper.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened: 20 to 1000 characters.'**
  String get reportFormCommentHelper;

  /// No description provided for @reportFormCommentTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 20 characters.'**
  String get reportFormCommentTooShort;

  /// No description provided for @reportFormScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Add screenshots, up to 3'**
  String get reportFormScreenshots;

  /// No description provided for @reportFormScreenshotRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove screenshot {index}'**
  String reportFormScreenshotRemove(int index);

  /// No description provided for @reportFormOffline.
  ///
  /// In en, this message translates to:
  /// **'This happened at an offline meetup'**
  String get reportFormOffline;

  /// No description provided for @reportFormOfflineDate.
  ///
  /// In en, this message translates to:
  /// **'Date of the meetup'**
  String get reportFormOfflineDate;

  /// No description provided for @reportFormOfflineDateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get reportFormOfflineDateConfirm;

  /// No description provided for @reportFormContact.
  ///
  /// In en, this message translates to:
  /// **'Kezin may contact me'**
  String get reportFormContact;

  /// No description provided for @reportFormNoteDefault.
  ///
  /// In en, this message translates to:
  /// **'Do not add extra personal data.'**
  String get reportFormNoteDefault;

  /// No description provided for @reportFormNoteOffline.
  ///
  /// In en, this message translates to:
  /// **'If this happened at an offline meetup, the other person may guess who reported it.'**
  String get reportFormNoteOffline;

  /// No description provided for @reportFormEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'If you are in danger now, call 112.'**
  String get reportFormEmergencyTitle;

  /// No description provided for @reportFormEmergencyAction.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get reportFormEmergencyAction;

  /// No description provided for @reportFormSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportFormSubmit;

  /// No description provided for @reportFormCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reportFormCancel;

  /// No description provided for @reportFormLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading the form'**
  String get reportFormLoadingTitle;

  /// No description provided for @reportFormLoadingDescription.
  ///
  /// In en, this message translates to:
  /// **'One moment.'**
  String get reportFormLoadingDescription;

  /// No description provided for @reportFormErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The form did not open'**
  String get reportFormErrorTitle;

  /// No description provided for @reportFormOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get reportFormOfflineTitle;

  /// No description provided for @reportFormRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get reportFormRetry;

  /// No description provided for @reportFormErrorOwnContent.
  ///
  /// In en, this message translates to:
  /// **'You cannot report your own content.'**
  String get reportFormErrorOwnContent;

  /// No description provided for @reportFormErrorTargetNotFound.
  ///
  /// In en, this message translates to:
  /// **'This is no longer available, so it cannot be reported.'**
  String get reportFormErrorTargetNotFound;

  /// No description provided for @reportFormErrorCategory.
  ///
  /// In en, this message translates to:
  /// **'This reason does not fit what you are reporting. Choose another.'**
  String get reportFormErrorCategory;

  /// No description provided for @reportFormErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'The report was not sent. Try again.'**
  String get reportFormErrorGeneric;

  /// No description provided for @reportFormQueued.
  ///
  /// In en, this message translates to:
  /// **'No connection. The report is saved and will be sent when you are back online.'**
  String get reportFormQueued;

  /// No description provided for @reportSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get reportSentTitle;

  /// No description provided for @reportSentBody.
  ///
  /// In en, this message translates to:
  /// **'A moderator will look at it and answer you.'**
  String get reportSentBody;

  /// No description provided for @reportSentDetails.
  ///
  /// In en, this message translates to:
  /// **'Case {number} - reply by {date}'**
  String reportSentDetails(String number, String date);

  /// No description provided for @reportSentExistingTitle.
  ///
  /// In en, this message translates to:
  /// **'You already reported this'**
  String get reportSentExistingTitle;

  /// No description provided for @reportSentExistingBody.
  ///
  /// In en, this message translates to:
  /// **'We have your earlier report, so no new case was created.'**
  String get reportSentExistingBody;

  /// No description provided for @reportSentDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reportSentDone;

  /// No description provided for @reportQueuedSentSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Your report was received. Case {number}.'**
  String reportQueuedSentSnackbar(String number);

  /// No description provided for @guestComplaintTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get guestComplaintTitle;

  /// No description provided for @guestComplaintIntro.
  ///
  /// In en, this message translates to:
  /// **'You can report without signing in. Write the details here, or send an e-mail.'**
  String get guestComplaintIntro;

  /// No description provided for @guestComplaintWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to {email}'**
  String guestComplaintWrite(String email);

  /// No description provided for @guestComplaintEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Your e-mail for the reply'**
  String get guestComplaintEmailLabel;

  /// No description provided for @guestComplaintEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address.'**
  String get guestComplaintEmailInvalid;

  /// No description provided for @guestComplaintSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send complaint'**
  String get guestComplaintSubmit;

  /// No description provided for @guestComplaintOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. The complaint was not sent. Try again when you are online.'**
  String get guestComplaintOffline;

  /// No description provided for @guestComplaintSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Complaint registered'**
  String get guestComplaintSentTitle;

  /// No description provided for @guestComplaintSentBody.
  ///
  /// In en, this message translates to:
  /// **'The reply with the case number will come to {email}.'**
  String guestComplaintSentBody(String email);

  /// No description provided for @safetyLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get safetyLoadingTitle;

  /// No description provided for @safetyErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This did not load'**
  String get safetyErrorTitle;

  /// No description provided for @caseTitle.
  ///
  /// In en, this message translates to:
  /// **'Your report'**
  String get caseTitle;

  /// No description provided for @caseNumber.
  ///
  /// In en, this message translates to:
  /// **'Case {number}'**
  String caseNumber(String number);

  /// No description provided for @caseDeadline.
  ///
  /// In en, this message translates to:
  /// **'Reply by {date}'**
  String caseDeadline(String date);

  /// No description provided for @caseTimeline.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get caseTimeline;

  /// No description provided for @caseReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get caseReply;

  /// No description provided for @caseAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get caseAppeal;

  /// No description provided for @caseStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get caseStatusReceived;

  /// No description provided for @caseStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get caseStatusInReview;

  /// No description provided for @caseStatusAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get caseStatusAnswered;

  /// No description provided for @caseStatusAppealed.
  ///
  /// In en, this message translates to:
  /// **'Appealed'**
  String get caseStatusAppealed;

  /// No description provided for @caseStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get caseStatusClosed;

  /// No description provided for @caseStatusOther.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get caseStatusOther;

  /// No description provided for @caseOutcomeActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Action taken'**
  String get caseOutcomeActionTaken;

  /// No description provided for @caseOutcomeNoViolation.
  ///
  /// In en, this message translates to:
  /// **'No violation found'**
  String get caseOutcomeNoViolation;

  /// No description provided for @appealOutcomeUpheld.
  ///
  /// In en, this message translates to:
  /// **'Appeal upheld'**
  String get appealOutcomeUpheld;

  /// No description provided for @appealOutcomeRejected.
  ///
  /// In en, this message translates to:
  /// **'Appeal rejected'**
  String get appealOutcomeRejected;

  /// No description provided for @appealOutcomeResolved.
  ///
  /// In en, this message translates to:
  /// **'Appeal resolved'**
  String get appealOutcomeResolved;

  /// No description provided for @decisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Decision about you'**
  String get decisionTitle;

  /// No description provided for @decisionRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get decisionRule;

  /// No description provided for @decisionFacts.
  ///
  /// In en, this message translates to:
  /// **'What it relies on'**
  String get decisionFacts;

  /// No description provided for @decisionDecidedOn.
  ///
  /// In en, this message translates to:
  /// **'Decided on {date}'**
  String decisionDecidedOn(String date);

  /// No description provided for @decisionEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Lasts until {date}'**
  String decisionEndsOn(String date);

  /// No description provided for @decisionAppealUntil.
  ///
  /// In en, this message translates to:
  /// **'You can appeal until {date}.'**
  String decisionAppealUntil(String date);

  /// No description provided for @appealTitle.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get appealTitle;

  /// No description provided for @appealIntro.
  ///
  /// In en, this message translates to:
  /// **'A person will review this decision again. You may add context.'**
  String get appealIntro;

  /// No description provided for @appealTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Context (optional)'**
  String get appealTextLabel;

  /// No description provided for @appealTextHelper.
  ///
  /// In en, this message translates to:
  /// **'If you add text, write 20 to 1000 characters.'**
  String get appealTextHelper;

  /// No description provided for @appealSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send appeal'**
  String get appealSubmit;

  /// No description provided for @appealSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Appeal sent'**
  String get appealSentTitle;

  /// No description provided for @appealSentBody.
  ///
  /// In en, this message translates to:
  /// **'A person will review it and you will see the outcome with reasons in My requests.'**
  String get appealSentBody;

  /// No description provided for @appealErrorWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'The time to appeal has passed.'**
  String get appealErrorWindowClosed;

  /// No description provided for @appealErrorAlreadyFiled.
  ///
  /// In en, this message translates to:
  /// **'You already appealed this.'**
  String get appealErrorAlreadyFiled;

  /// No description provided for @appealErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This cannot be appealed.'**
  String get appealErrorNotAllowed;

  /// No description provided for @appealErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. The appeal was not sent.'**
  String get appealErrorOffline;

  /// No description provided for @caseOpenReply.
  ///
  /// In en, this message translates to:
  /// **'Open reply'**
  String get caseOpenReply;

  /// No description provided for @blockScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockScreenTitle;

  /// No description provided for @blockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block this person?'**
  String get blockConfirmTitle;

  /// No description provided for @blockEffects.
  ///
  /// In en, this message translates to:
  /// **'They will not see your events, open your event links, join them, invite you or message you. Their messages are hidden for you. They are not told.'**
  String get blockEffects;

  /// No description provided for @blockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockConfirm;

  /// No description provided for @blockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Person blocked'**
  String get blockedTitle;

  /// No description provided for @blockedBody.
  ///
  /// In en, this message translates to:
  /// **'They no longer reach you or your events. You can unblock them in Settings.'**
  String get blockedBody;

  /// No description provided for @blockAlsoReport.
  ///
  /// In en, this message translates to:
  /// **'Also report'**
  String get blockAlsoReport;

  /// No description provided for @blockSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked'**
  String blockSnackbar(String name);

  /// No description provided for @blockUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get blockUndo;

  /// No description provided for @blockErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This person cannot be blocked.'**
  String get blockErrorNotAllowed;

  /// No description provided for @blockErrorSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot block yourself.'**
  String get blockErrorSelf;

  /// No description provided for @blockErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person is no longer available.'**
  String get blockErrorNotFound;

  /// No description provided for @blockErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Blocking needs the network.'**
  String get blockErrorOffline;

  /// No description provided for @blockErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'This did not work. Try again.'**
  String get blockErrorGeneric;

  /// No description provided for @blockedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsersTitle;

  /// No description provided for @blockedUsersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No blocked users'**
  String get blockedUsersEmptyTitle;

  /// No description provided for @blockedUsersEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'People you block will appear here.'**
  String get blockedUsersEmptyDescription;

  /// No description provided for @blockedUsersUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedUsersUnblock;

  /// No description provided for @reportFormAlsoBlock.
  ///
  /// In en, this message translates to:
  /// **'Also block this user'**
  String get reportFormAlsoBlock;

  /// No description provided for @reportSentBlocked.
  ///
  /// In en, this message translates to:
  /// **'The person is blocked too.'**
  String get reportSentBlocked;

  /// No description provided for @automatedDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic restriction'**
  String get automatedDecisionTitle;

  /// No description provided for @automatedDecisionAppliedOn.
  ///
  /// In en, this message translates to:
  /// **'Applied on {date}'**
  String automatedDecisionAppliedOn(String date);

  /// No description provided for @automatedDecisionLiftedOn.
  ///
  /// In en, this message translates to:
  /// **'Lifted on {date}'**
  String automatedDecisionLiftedOn(String date);

  /// No description provided for @automatedDecisionWhatChanged.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get automatedDecisionWhatChanged;

  /// No description provided for @automatedDecisionWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get automatedDecisionWhy;

  /// No description provided for @automatedDecisionHowToLift.
  ///
  /// In en, this message translates to:
  /// **'How it is lifted'**
  String get automatedDecisionHowToLift;

  /// No description provided for @automatedDecisionAppeal.
  ///
  /// In en, this message translates to:
  /// **'Your appeal'**
  String get automatedDecisionAppeal;

  /// No description provided for @automatedDecisionReviewNote.
  ///
  /// In en, this message translates to:
  /// **'A person reviews an appeal within 3 working days.'**
  String get automatedDecisionReviewNote;

  /// No description provided for @automatedDecisionOpenAppeal.
  ///
  /// In en, this message translates to:
  /// **'Open appeal'**
  String get automatedDecisionOpenAppeal;

  /// No description provided for @appealAutomatedIntro.
  ///
  /// In en, this message translates to:
  /// **'A person will review this automatic decision within 3 working days. You may add context.'**
  String get appealAutomatedIntro;

  /// No description provided for @reportFormDepicted.
  ///
  /// In en, this message translates to:
  /// **'I am the person in this photo and object to it'**
  String get reportFormDepicted;

  /// No description provided for @reportFormDepictedDescription.
  ///
  /// In en, this message translates to:
  /// **'The photo is hidden for everyone while a moderator reviews it.'**
  String get reportFormDepictedDescription;

  /// No description provided for @reportSentPhotoHidden.
  ///
  /// In en, this message translates to:
  /// **'The photo is hidden for everyone until the review ends.'**
  String get reportSentPhotoHidden;
}

class _ClientSafetyLocalizationsDelegate
    extends LocalizationsDelegate<ClientSafetyLocalizations> {
  const _ClientSafetyLocalizationsDelegate();

  @override
  Future<ClientSafetyLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientSafetyLocalizations>(
      lookupClientSafetyLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientSafetyLocalizationsDelegate old) => false;
}

ClientSafetyLocalizations lookupClientSafetyLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientSafetyLocalizationsEn();
    case 'kk':
      return ClientSafetyLocalizationsKk();
    case 'ru':
      return ClientSafetyLocalizationsRu();
  }

  throw FlutterError(
    'ClientSafetyLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
