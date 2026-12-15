// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations_en.dart';
import 'client_attendance_localizations_kk.dart';
import 'client_attendance_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientAttendanceLocalizations
/// returned by `ClientAttendanceLocalizations.of(context)`.
///
/// Applications need to include `ClientAttendanceLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_attendance_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientAttendanceLocalizations.localizationsDelegates,
///   supportedLocales: ClientAttendanceLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientAttendanceLocalizations.supportedLocales
/// property.
abstract class ClientAttendanceLocalizations {
  ClientAttendanceLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientAttendanceLocalizations of(BuildContext context) {
    return Localizations.of<ClientAttendanceLocalizations>(
      context,
      ClientAttendanceLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientAttendanceLocalizations> delegate =
      _ClientAttendanceLocalizationsDelegate();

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

  /// App bar title of the Organizer's QR screen (BRQ-06 S1).
  ///
  /// In en, this message translates to:
  /// **'Event QR code'**
  String get eventQrTitle;

  /// Hint under the QR code (BRQ-06 S1 step 1).
  ///
  /// In en, this message translates to:
  /// **'Show this code to participants at the meeting point.'**
  String get eventQrHint;

  /// Counter of marked people, the Organizer included (BRQ-06 S1 step 3, R11), never a percent.
  ///
  /// In en, this message translates to:
  /// **'Marked {marked} of {total}'**
  String eventQrMarked(int marked, int total);

  /// The window of the QR code, 1 hour before the start to 2 hours after the end (BRQ-06 R2), in Almaty time.
  ///
  /// In en, this message translates to:
  /// **'The code works from {from} to {to}.'**
  String eventQrWindow(DateTime from, DateTime to);

  /// Button of the event QR screen that opens the Organizer check-off.
  ///
  /// In en, this message translates to:
  /// **'Mark manually'**
  String get eventQrMarkManually;

  /// No description provided for @eventQrNotYetValid.
  ///
  /// In en, this message translates to:
  /// **'The code is not active yet.'**
  String get eventQrNotYetValid;

  /// No description provided for @eventQrExpired.
  ///
  /// In en, this message translates to:
  /// **'The code is no longer active.'**
  String get eventQrExpired;

  /// No description provided for @eventQrLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading the code'**
  String get eventQrLoadingTitle;

  /// No description provided for @eventQrLoadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get eventQrLoadingDescription;

  /// No description provided for @eventQrUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The code is not available'**
  String get eventQrUnavailableTitle;

  /// No description provided for @eventQrUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'A QR code is shown only to the Organizer of a published event that has not been cancelled.'**
  String get eventQrUnavailableDescription;

  /// No description provided for @eventQrOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get eventQrOfflineTitle;

  /// No description provided for @eventQrOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to show the code.'**
  String get eventQrOfflineDescription;

  /// No description provided for @eventQrErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the code'**
  String get eventQrErrorTitle;

  /// No description provided for @eventQrRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventQrRetry;

  /// No description provided for @eventQrBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get eventQrBack;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scannerTitle;

  /// No description provided for @scannerHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the Organizer\'s QR code'**
  String get scannerHint;

  /// No description provided for @scannerChecking.
  ///
  /// In en, this message translates to:
  /// **'Recording your attendance…'**
  String get scannerChecking;

  /// No description provided for @scannerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re marked as present'**
  String get scannerDoneTitle;

  /// No description provided for @scannerDoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Your attendance at this meeting is recorded.'**
  String get scannerDoneDescription;

  /// No description provided for @scannerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get scannerDone;

  /// No description provided for @scannerAlreadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Already recorded'**
  String get scannerAlreadyTitle;

  /// No description provided for @scannerAlreadyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your attendance is already recorded. Nothing was added twice.'**
  String get scannerAlreadyDescription;

  /// No description provided for @scannerQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Will be sent when online'**
  String get scannerQueuedTitle;

  /// No description provided for @scannerQueuedDescription.
  ///
  /// In en, this message translates to:
  /// **'The scan is saved on this phone and will be sent when the connection is back, while the code is still valid.'**
  String get scannerQueuedDescription;

  /// No description provided for @scannerOtherEventTitle.
  ///
  /// In en, this message translates to:
  /// **'This code belongs to another event'**
  String get scannerOtherEventTitle;

  /// No description provided for @scannerOtherEventDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the page of the event you came to and scan its code.'**
  String get scannerOtherEventDescription;

  /// No description provided for @scannerNotYetValidTitle.
  ///
  /// In en, this message translates to:
  /// **'The code is not active yet'**
  String get scannerNotYetValidTitle;

  /// No description provided for @scannerExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'The code is no longer active'**
  String get scannerExpiredTitle;

  /// No description provided for @scannerWindowDescription.
  ///
  /// In en, this message translates to:
  /// **'The code works from 1 hour before the start until 2 hours after the end. The Organizer can mark you present instead.'**
  String get scannerWindowDescription;

  /// No description provided for @scannerInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This is not a Kezin code'**
  String get scannerInvalidTitle;

  /// No description provided for @scannerInvalidDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code the Organizer shows in the Kezin app.'**
  String get scannerInvalidDescription;

  /// No description provided for @scannerOrganizerTitle.
  ///
  /// In en, this message translates to:
  /// **'You are the Organizer'**
  String get scannerOrganizerTitle;

  /// No description provided for @scannerOrganizerDescription.
  ///
  /// In en, this message translates to:
  /// **'Your attendance is recorded automatically when the event starts.'**
  String get scannerOrganizerDescription;

  /// No description provided for @scannerNotJoinableTitle.
  ///
  /// In en, this message translates to:
  /// **'You cannot join with this code'**
  String get scannerNotJoinableTitle;

  /// No description provided for @scannerJoinStartedDescription.
  ///
  /// In en, this message translates to:
  /// **'The event has already started, so joining from the scanner is closed. The Organizer can mark you present.'**
  String get scannerJoinStartedDescription;

  /// No description provided for @scannerJoinApprovalDescription.
  ///
  /// In en, this message translates to:
  /// **'This event needs the Organizer\'s approval. Send a join request from the event page.'**
  String get scannerJoinApprovalDescription;

  /// No description provided for @scannerJoinRestrictionDescription.
  ///
  /// In en, this message translates to:
  /// **'This event is not open to your profile.'**
  String get scannerJoinRestrictionDescription;

  /// No description provided for @scannerJoinInvitationDescription.
  ///
  /// In en, this message translates to:
  /// **'This is a private event. You can join it only by invitation.'**
  String get scannerJoinInvitationDescription;

  /// No description provided for @scannerJoinFullDescription.
  ///
  /// In en, this message translates to:
  /// **'The event is full.'**
  String get scannerJoinFullDescription;

  /// No description provided for @scannerJoinGenderDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your gender in the join form on the event page, then scan again.'**
  String get scannerJoinGenderDescription;

  /// No description provided for @scannerUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in is not available'**
  String get scannerUnavailableTitle;

  /// No description provided for @scannerUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'The code cannot be used for this event now. The Organizer can mark you present.'**
  String get scannerUnavailableDescription;

  /// No description provided for @scannerErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not record your attendance'**
  String get scannerErrorTitle;

  /// No description provided for @scannerScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scannerScanAgain;

  /// No description provided for @scannerBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get scannerBack;

  /// No description provided for @scannerPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get scannerPermissionTitle;

  /// No description provided for @scannerPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera in the phone settings to scan the code. Or ask the Organizer to mark you present.'**
  String get scannerPermissionDescription;

  /// No description provided for @scannerOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get scannerOpenSettings;

  /// No description provided for @scannerJoinOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not a participant yet'**
  String get scannerJoinOfferTitle;

  /// No description provided for @scannerJoinOfferDescription.
  ///
  /// In en, this message translates to:
  /// **'Join this event and mark your attendance in one step.'**
  String get scannerJoinOfferDescription;

  /// No description provided for @scannerJoinAndCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Join and check in'**
  String get scannerJoinAndCheckIn;

  /// No description provided for @scannerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get scannerCancel;

  /// No description provided for @scannerJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'You joined and are marked as present'**
  String get scannerJoinedTitle;

  /// No description provided for @scannerJoinedDescription.
  ///
  /// In en, this message translates to:
  /// **'You are a participant now and your attendance is recorded.'**
  String get scannerJoinedDescription;

  /// No description provided for @checkOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Who was there'**
  String get checkOffTitle;

  /// No description provided for @checkOffOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get checkOffOrganizer;

  /// Live counter of «Кто был», the Organizer included (BRQ-06 S2, AC14), never a percent.
  ///
  /// In en, this message translates to:
  /// **'Marked {marked} of {total}'**
  String checkOffMarked(int marked, int total);

  /// Final counter after end + 24 h and after «Done» (BRQ-06 S2 step 2, AC15), never a percent.
  ///
  /// In en, this message translates to:
  /// **'{came} of {total} came'**
  String checkOffCame(int came, int total);

  /// No description provided for @checkOffNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Attendance not recorded'**
  String get checkOffNotRecorded;

  /// No description provided for @checkOffReadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Changes are closed. To correct attendance, contact moderation.'**
  String get checkOffReadOnlyHint;

  /// No description provided for @checkOffDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get checkOffDone;

  /// No description provided for @checkOffRemoveQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the QR mark?'**
  String get checkOffRemoveQrTitle;

  /// No description provided for @checkOffRemoveQrDescription.
  ///
  /// In en, this message translates to:
  /// **'This person marked themselves present by scanning the code. Removing the mark deletes their attendance record.'**
  String get checkOffRemoveQrDescription;

  /// No description provided for @checkOffRemoveQrConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove mark'**
  String get checkOffRemoveQrConfirm;

  /// No description provided for @checkOffRemoveQrCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get checkOffRemoveQrCancel;

  /// No description provided for @checkOffLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading the list'**
  String get checkOffLoadingTitle;

  /// No description provided for @checkOffLoadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get checkOffLoadingDescription;

  /// No description provided for @checkOffNotOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Not open yet'**
  String get checkOffNotOpenTitle;

  /// No description provided for @checkOffNotOpenDescription.
  ///
  /// In en, this message translates to:
  /// **'You can mark who came once the event starts.'**
  String get checkOffNotOpenDescription;

  /// No description provided for @checkOffUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The list is not available'**
  String get checkOffUnavailableTitle;

  /// No description provided for @checkOffUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'Attendance is shown only to the Organizer of an event that has not been cancelled.'**
  String get checkOffUnavailableDescription;

  /// No description provided for @checkOffOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get checkOffOfflineTitle;

  /// No description provided for @checkOffOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to see who came.'**
  String get checkOffOfflineDescription;

  /// No description provided for @checkOffErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list'**
  String get checkOffErrorTitle;

  /// No description provided for @checkOffRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get checkOffRetry;

  /// No description provided for @checkOffBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get checkOffBack;
}

class _ClientAttendanceLocalizationsDelegate
    extends LocalizationsDelegate<ClientAttendanceLocalizations> {
  const _ClientAttendanceLocalizationsDelegate();

  @override
  Future<ClientAttendanceLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientAttendanceLocalizations>(
      lookupClientAttendanceLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientAttendanceLocalizationsDelegate old) => false;
}

ClientAttendanceLocalizations lookupClientAttendanceLocalizations(
  Locale locale,
) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientAttendanceLocalizationsEn();
    case 'kk':
      return ClientAttendanceLocalizationsKk();
    case 'ru':
      return ClientAttendanceLocalizationsRu();
  }

  throw FlutterError(
    'ClientAttendanceLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
