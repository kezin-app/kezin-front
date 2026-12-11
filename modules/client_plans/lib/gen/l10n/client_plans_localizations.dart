// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_plans_localizations_en.dart';
import 'client_plans_localizations_kk.dart';
import 'client_plans_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientPlansLocalizations
/// returned by `ClientPlansLocalizations.of(context)`.
///
/// Applications need to include `ClientPlansLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_plans_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientPlansLocalizations.localizationsDelegates,
///   supportedLocales: ClientPlansLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientPlansLocalizations.supportedLocales
/// property.
abstract class ClientPlansLocalizations {
  ClientPlansLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientPlansLocalizations of(BuildContext context) {
    return Localizations.of<ClientPlansLocalizations>(
      context,
      ClientPlansLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientPlansLocalizations> delegate =
      _ClientPlansLocalizationsDelegate();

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

  /// Title of a Draft without a title.
  ///
  /// In en, this message translates to:
  /// **'Untitled event'**
  String get planDraftUntitled;

  /// Date line of a Draft without a start.
  ///
  /// In en, this message translates to:
  /// **'Date not set'**
  String get planNoDate;

  /// Date and time of an item.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String planDateTime(DateTime date, DateTime time);

  /// Day of the card stub.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String planDay(DateTime date);

  /// Month of the card stub.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String planMonth(DateTime date);

  /// Weekday of the card stub.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String planWeekday(DateTime date);

  /// Status of a joined event.
  ///
  /// In en, this message translates to:
  /// **'You are going'**
  String get planStatusGoing;

  /// Status of a join request.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get planStatusPending;

  /// Status on the waitlist.
  ///
  /// In en, this message translates to:
  /// **'On the waitlist'**
  String get planStatusWaitlisted;

  /// Status on the waitlist with the position.
  ///
  /// In en, this message translates to:
  /// **'Waitlist: place {position}'**
  String planStatusWaitlistedPosition(int position);

  /// Status of an own published event.
  ///
  /// In en, this message translates to:
  /// **'You organize'**
  String get planStatusOrganizing;

  /// Status of the Draft on this device.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get planStatusDraft;

  /// Status of an own event under review.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get planStatusUnderReview;

  /// Status of a cancelled event.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get planStatusCancelled;

  /// Status of a cancelled event with its reason.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {reason}'**
  String planStatusCancelledWithReason(String reason);

  /// Next action: confirm attendance (opens the event page).
  ///
  /// In en, this message translates to:
  /// **'I\'m coming'**
  String get planActionConfirm;

  /// Next action for the Organizer.
  ///
  /// In en, this message translates to:
  /// **'Show QR'**
  String get planActionShowQr;

  /// Next action for a participant.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get planActionScanQr;

  /// Empty state of the upcoming list.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events'**
  String get planUpcomingEmptyTitle;

  /// Description of the empty upcoming list.
  ///
  /// In en, this message translates to:
  /// **'Events you join or organize will appear here.'**
  String get planUpcomingEmptyDescription;

  /// Opens the feed.
  ///
  /// In en, this message translates to:
  /// **'Find an event'**
  String get planFindEvent;

  /// Opens the event form.
  ///
  /// In en, this message translates to:
  /// **'Create an event'**
  String get planCreateEvent;

  /// Error state title.
  ///
  /// In en, this message translates to:
  /// **'Could not load your events'**
  String get planLoadErrorTitle;

  /// Error state description.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get planLoadErrorDescription;

  /// Offline state description.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get planOfflineDescription;

  /// Banner over the cached list (BRQ-08 A9).
  ///
  /// In en, this message translates to:
  /// **'No connection. This is the list from your last visit.'**
  String get planOfflineBanner;

  /// Retries the load.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get planRetry;

  /// Tab of My events with upcoming events.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get planTabUpcoming;

  /// Tab of My events with past events.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get planTabPast;

  /// Accessible name of the My events tab bar.
  ///
  /// In en, this message translates to:
  /// **'My events lists'**
  String get planTabsLabel;

  /// Status of a past event with an Attendance Record (BRQ-08 R1).
  ///
  /// In en, this message translates to:
  /// **'You were there'**
  String get planStatusAttended;

  /// Status of a recorded past event without the user's record; seen only by the user (BRQ-08 R1).
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get planStatusMissed;

  /// Status of a past participation not yet recorded (Q-PLANS-2).
  ///
  /// In en, this message translates to:
  /// **'Attendance not recorded yet'**
  String get planStatusUnrecorded;

  /// Status of an own past event while the check-off is open (BRQ-08 R2).
  ///
  /// In en, this message translates to:
  /// **'You organized this event'**
  String get planStatusAuthor;

  /// Status of an own past event with a recorded check-off (BRQ-08 R2).
  ///
  /// In en, this message translates to:
  /// **'You organized this event · Attendance recorded'**
  String get planStatusAuthorRecorded;

  /// Status of an own past event without a check-off (BRQ-08 R2).
  ///
  /// In en, this message translates to:
  /// **'You organized this event · Attendance not recorded'**
  String get planStatusAuthorNotRecorded;

  /// Next action of an own event until end + 24 h; opens Who was there (BRQ-08 R2).
  ///
  /// In en, this message translates to:
  /// **'Check off who came'**
  String get planActionCheckOff;

  /// Empty state of the past list.
  ///
  /// In en, this message translates to:
  /// **'No past events yet'**
  String get planPastEmptyTitle;

  /// Description of the empty past list.
  ///
  /// In en, this message translates to:
  /// **'Events you attended or organized will stay here.'**
  String get planPastEmptyDescription;

  /// Tab of My events with saved events (Q-SAVE).
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get planTabSaved;

  /// Status of a saved event that is over.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get planSavedEnded;

  /// Status of a saved event that is hidden.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get planSavedHidden;

  /// Status of a saved event without seats.
  ///
  /// In en, this message translates to:
  /// **'No seats'**
  String get planSavedFull;

  /// Status of a saved event with free seats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat left} other{{count} seats left}}'**
  String planSavedSeatsLeft(int count);

  /// Snackbar after unsaving an event.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get planSavedRemoved;

  /// Snackbar action that saves the event again.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planSavedUndo;

  /// Snackbar when an unsave or undo failed.
  ///
  /// In en, this message translates to:
  /// **'Could not update saved events. Try again.'**
  String get planSavedUpdateFailed;

  /// Empty state of the saved list.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get planSavedEmptyTitle;

  /// Description of the empty saved list: how to save events.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on an event card to save it for later.'**
  String get planSavedEmptyDescription;

  /// Chat entry of a My events item without unread messages, or of a read-only chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get planChatEntry;

  /// Chat entry of a My events item with unread messages; count is the number, capped at 99+.
  ///
  /// In en, this message translates to:
  /// **'Chat · {count}'**
  String planChatEntryUnread(String count);

  /// Title of the guest wall of the myEvents tab.
  ///
  /// In en, this message translates to:
  /// **'Your meetups will be here'**
  String get myEventsWallTitle;

  /// Description under the title of the guest wall of the myEvents tab.
  ///
  /// In en, this message translates to:
  /// **'Register and the meetups you join will appear here together with their chats.'**
  String get myEventsWallDescription;

  /// What an account unlocks: a benefit row of the guest wall of the myEvents tab.
  ///
  /// In en, this message translates to:
  /// **'Your sign-ups and your meetups'**
  String get myEventsWallBenefitSignUps;

  /// What an account unlocks: a benefit row of the guest wall of the myEvents tab.
  ///
  /// In en, this message translates to:
  /// **'Meetup chats'**
  String get myEventsWallBenefitChats;

  /// What an account unlocks: a benefit row of the guest wall of the myEvents tab.
  ///
  /// In en, this message translates to:
  /// **'Reminders and attendance confirmation'**
  String get myEventsWallBenefitReminders;
}

class _ClientPlansLocalizationsDelegate
    extends LocalizationsDelegate<ClientPlansLocalizations> {
  const _ClientPlansLocalizationsDelegate();

  @override
  Future<ClientPlansLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientPlansLocalizations>(
      lookupClientPlansLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientPlansLocalizationsDelegate old) => false;
}

ClientPlansLocalizations lookupClientPlansLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientPlansLocalizationsEn();
    case 'kk':
      return ClientPlansLocalizationsKk();
    case 'ru':
      return ClientPlansLocalizationsRu();
  }

  throw FlutterError(
    'ClientPlansLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
