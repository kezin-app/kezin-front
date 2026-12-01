// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_events_localizations_en.dart';
import 'client_events_localizations_kk.dart';
import 'client_events_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientEventsLocalizations
/// returned by `ClientEventsLocalizations.of(context)`.
///
/// Applications need to include `ClientEventsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_events_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientEventsLocalizations.localizationsDelegates,
///   supportedLocales: ClientEventsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientEventsLocalizations.supportedLocales
/// property.
abstract class ClientEventsLocalizations {
  ClientEventsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientEventsLocalizations of(BuildContext context) {
    return Localizations.of<ClientEventsLocalizations>(
      context,
      ClientEventsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientEventsLocalizations> delegate =
      _ClientEventsLocalizationsDelegate();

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

  /// Title of the event page app bar.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get eventPageTitle;

  /// Title of the loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading the event'**
  String get eventPageLoadingTitle;

  /// Description of the loading state.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get eventPageLoadingDescription;

  /// Title when the event is unknown, hidden or unavailable (BRQ-03 A8, BRQ-01 AC14).
  ///
  /// In en, this message translates to:
  /// **'Event not found'**
  String get eventPageNotFoundTitle;

  /// Description of the not found state.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed or is no longer available.'**
  String get eventPageNotFoundDescription;

  /// Back action of the not found and error states.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get eventPageBack;

  /// Retry action of the error states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventPageRetry;

  /// Title of the error state.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the event'**
  String get eventPageErrorTitle;

  /// Title of the offline state.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get eventPageOfflineTitle;

  /// Description of the offline state.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and try again.'**
  String get eventPageOfflineDescription;

  /// Title of the rate limit state (BRQ-01 A2).
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get eventPageRateLimitedTitle;

  /// Description of the rate limit state.
  ///
  /// In en, this message translates to:
  /// **'Try again in a minute.'**
  String get eventPageRateLimitedDescription;

  /// Label of a completed event (BRQ-01 A20).
  ///
  /// In en, this message translates to:
  /// **'Event ended'**
  String get eventPageEnded;

  /// Label of a cancelled event.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get eventPageCancelled;

  /// Reason of the cancellation.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String eventPageCancelledReason(String reason);

  /// Section title of the description.
  ///
  /// In en, this message translates to:
  /// **'About the event'**
  String get eventPageAboutTitle;

  /// Section title of the facts.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get eventPageDetailsTitle;

  /// Date line, for example "Sat, Nov 7".
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String eventPageDate(DateTime date);

  /// Time line, for example "08:00 – 11:00".
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String eventPageTimeRange(DateTime start, DateTime end);

  /// Time line without an end.
  ///
  /// In en, this message translates to:
  /// **'{start}'**
  String eventPageTimeStart(DateTime start);

  /// Participants including the organizer (D-4).
  ///
  /// In en, this message translates to:
  /// **'{participants} of {capacity} going'**
  String eventPageParticipants(int participants, int capacity);

  /// Seats left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} seat left} other{{count} seats left}}'**
  String eventPageSeatsLeft(int count);

  /// Label of a full event.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get eventPageFull;

  /// Label of a full event with an open waitlist (BRQ-03 A1).
  ///
  /// In en, this message translates to:
  /// **'Full · Waitlist'**
  String get eventPageFullWaitlist;

  /// Event languages.
  ///
  /// In en, this message translates to:
  /// **'Languages: {languages}'**
  String eventPageLanguages(String languages);

  /// Language name.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get eventPageLanguageRu;

  /// Language name.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get eventPageLanguageKk;

  /// Language name.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get eventPageLanguageEn;

  /// Language name.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get eventPageLanguageOther;

  /// Skill level line.
  ///
  /// In en, this message translates to:
  /// **'Level: {level}'**
  String eventPageSkillLevel(String level);

  /// Skill level.
  ///
  /// In en, this message translates to:
  /// **'any'**
  String get eventPageSkillAny;

  /// Skill level.
  ///
  /// In en, this message translates to:
  /// **'beginner'**
  String get eventPageSkillBeginner;

  /// Skill level.
  ///
  /// In en, this message translates to:
  /// **'intermediate'**
  String get eventPageSkillIntermediate;

  /// Skill level.
  ///
  /// In en, this message translates to:
  /// **'advanced'**
  String get eventPageSkillAdvanced;

  /// Equipment line.
  ///
  /// In en, this message translates to:
  /// **'Bring: {equipment}'**
  String eventPageEquipment(String equipment);

  /// Cost outside the app (BRQ-04 A4).
  ///
  /// In en, this message translates to:
  /// **'Paid outside Kezin: {amount} ₸ — {covers}'**
  String eventPageCostOutside(int amount, String covers);

  /// How the cost outside is paid.
  ///
  /// In en, this message translates to:
  /// **'How to pay: {howPaid}'**
  String eventPageCostHowPaid(String howPaid);

  /// Section title of the organizer block.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get eventPageOrganizerTitle;

  /// Events the organizer posted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} event posted} other{{count} events posted}}'**
  String eventPageOrganizerCreated(int count);

  /// Events the organizer attended.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} attended} other{{count} attended}}'**
  String eventPageOrganizerAttended(int count);

  /// Attendance rate of the organizer.
  ///
  /// In en, this message translates to:
  /// **'Attendance {rate}'**
  String eventPageOrganizerAttendance(String rate);

  /// Attendance percent.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String eventPageOrganizerAttendanceValue(int percent);

  /// Attendance before 3 recorded events (BRQ-02 R3).
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get eventPageOrganizerAttendanceNone;

  /// Commercial badge of the organizer (BRQ-02 R9).
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get eventPageCommercial;

  /// Section title of the map.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get eventPageWhereTitle;

  /// Meeting Point label of the map.
  ///
  /// In en, this message translates to:
  /// **'Meeting point: {address}'**
  String eventPageMeetLabel(String address);

  /// Meeting Point label with its note.
  ///
  /// In en, this message translates to:
  /// **'Meeting point: {address} ({note})'**
  String eventPageMeetLabelNote(String address, String note);

  /// Event Location label of the map.
  ///
  /// In en, this message translates to:
  /// **'Event: {address}'**
  String eventPageVisitLabel(String address);

  /// Button that opens the device map app.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get eventPageRoute;

  /// Screen reader name of the meeting marker.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get eventPageMeetMarker;

  /// Screen reader name of the event marker.
  ///
  /// In en, this message translates to:
  /// **'Event location'**
  String get eventPageVisitMarker;

  /// Hours of a place on the event date.
  ///
  /// In en, this message translates to:
  /// **'Open {intervals}'**
  String eventPagePlaceHoursOpen(String intervals);

  /// The place is closed on the event date.
  ///
  /// In en, this message translates to:
  /// **'Closed on this date'**
  String get eventPagePlaceHoursClosed;

  /// Hours with the date of the last check (BRQ-04 R14).
  ///
  /// In en, this message translates to:
  /// **'{hours} · as of {date}'**
  String eventPagePlaceHoursAsOf(String hours, DateTime date);

  /// The place has no hours for the date.
  ///
  /// In en, this message translates to:
  /// **'Hours not specified'**
  String get eventPagePlaceHoursUnknown;
}

class _ClientEventsLocalizationsDelegate
    extends LocalizationsDelegate<ClientEventsLocalizations> {
  const _ClientEventsLocalizationsDelegate();

  @override
  Future<ClientEventsLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientEventsLocalizations>(
      lookupClientEventsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientEventsLocalizationsDelegate old) => false;
}

ClientEventsLocalizations lookupClientEventsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientEventsLocalizationsEn();
    case 'kk':
      return ClientEventsLocalizationsKk();
    case 'ru':
      return ClientEventsLocalizationsRu();
  }

  throw FlutterError(
    'ClientEventsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
