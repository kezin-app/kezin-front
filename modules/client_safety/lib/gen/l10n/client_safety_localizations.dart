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
