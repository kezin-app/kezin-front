// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations_en.dart';
import 'client_feed_localizations_kk.dart';
import 'client_feed_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientFeedLocalizations
/// returned by `ClientFeedLocalizations.of(context)`.
///
/// Applications need to include `ClientFeedLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_feed_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientFeedLocalizations.localizationsDelegates,
///   supportedLocales: ClientFeedLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientFeedLocalizations.supportedLocales
/// property.
abstract class ClientFeedLocalizations {
  ClientFeedLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientFeedLocalizations of(BuildContext context) {
    return Localizations.of<ClientFeedLocalizations>(
      context,
      ClientFeedLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientFeedLocalizations> delegate =
      _ClientFeedLocalizationsDelegate();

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

  /// Title of the guest onboarding (BRQ-01 S1).
  ///
  /// In en, this message translates to:
  /// **'Welcome to {appName}'**
  String onboardingTitle(String appName);

  /// Description of the guest onboarding; the choices stay on the device (R2).
  ///
  /// In en, this message translates to:
  /// **'Pick your city and what you like, and the feed will fit you. You can skip this. Your choices stay on this phone and no account is needed.'**
  String get onboardingDescription;

  /// Label of the city field of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get onboardingCityLabel;

  /// Title of the interest chips of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get onboardingInterestsTitle;

  /// Finishes the onboarding with the choices.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Finishes the onboarding with no choices.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Retry action of the onboarding load state.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get onboardingRetry;

  /// Title while the onboarding loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get onboardingLoadingTitle;

  /// Title of the offline state of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get onboardingOfflineTitle;

  /// Title of the error state of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'Could not load the options'**
  String get onboardingErrorTitle;

  /// Description while the onboarding loads.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get onboardingLoadingDescription;

  /// Title of the explanation shown before the location dialog (consent C2).
  ///
  /// In en, this message translates to:
  /// **'Show events near you?'**
  String get nearYouExplanationTitle;

  /// Body of the explanation: approximate location, on the device, not stored.
  ///
  /// In en, this message translates to:
  /// **'The app uses your approximate location only to put events closest to you first. Your location stays on your phone and is not stored.'**
  String get nearYouExplanationBody;

  /// Allow on the location explanation; the system dialog follows.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get nearYouExplanationAllow;

  /// Not now on the location explanation.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get nearYouExplanationNotNow;

  /// Title of the district picker.
  ///
  /// In en, this message translates to:
  /// **'Choose a district'**
  String get districtPickerTitle;

  /// Description of the district picker.
  ///
  /// In en, this message translates to:
  /// **'Events in this district come first in your feed.'**
  String get districtPickerDescription;

  /// Accessible name of the progress while districts load.
  ///
  /// In en, this message translates to:
  /// **'Loading districts'**
  String get districtPickerLoading;

  /// Retry on the district picker.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get districtPickerRetry;

  /// Offline title of the district picker.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get districtPickerOfflineTitle;

  /// Error title of the district picker.
  ///
  /// In en, this message translates to:
  /// **'Could not load districts'**
  String get districtPickerErrorTitle;

  /// Empty title of the district picker.
  ///
  /// In en, this message translates to:
  /// **'No districts yet'**
  String get districtPickerEmptyTitle;

  /// Empty description of the district picker.
  ///
  /// In en, this message translates to:
  /// **'The feed shows events of the whole city.'**
  String get districtPickerEmptyDescription;

  /// Title of the banner shown when location is denied permanently.
  ///
  /// In en, this message translates to:
  /// **'Location is off for the app'**
  String get nearYouSettingsTitle;

  /// Message of the banner shown when location is denied permanently.
  ///
  /// In en, this message translates to:
  /// **'Your chosen district is used. To use your location, turn it on in the settings.'**
  String get nearYouSettingsMessage;

  /// Action of the banner that opens the settings of the app.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get nearYouSettingsOpen;

  /// Feed group header (BRQ-03 S1).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get feedTimeGroupToday;

  /// Feed group header.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get feedTimeGroupTomorrow;

  /// Feed group header.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get feedTimeGroupThisWeekend;

  /// Feed group header.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get feedTimeGroupLater;

  /// End of the feed (BRQ-03 A11).
  ///
  /// In en, this message translates to:
  /// **'That\'s all for now'**
  String get feedEnd;

  /// Retry action of the feed states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get feedRetry;

  /// Title of the feed loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading events'**
  String get feedLoadingTitle;

  /// Description of the feed loading state.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get feedLoadingDescription;

  /// Title of the feed error state.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the feed'**
  String get feedErrorTitle;

  /// Title of the feed offline state without a cache (BRQ-03 A3).
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get feedOfflineTitle;

  /// Description of the feed offline state.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and try again.'**
  String get feedOfflineDescription;

  /// Title of the guest rate limit state (BRQ-03 A7).
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get feedRateLimitedTitle;

  /// Description of the rate limit state.
  ///
  /// In en, this message translates to:
  /// **'Try again in a minute.'**
  String get feedRateLimitedDescription;

  /// Title of the empty feed.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get feedEmptyTitle;

  /// Description of the empty feed.
  ///
  /// In en, this message translates to:
  /// **'New events will appear here.'**
  String get feedEmptyDescription;

  /// Banner over the cached feed (BRQ-03 A3).
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing the events loaded last.'**
  String get feedOfflineBanner;

  /// Banner when pull to refresh failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh the feed'**
  String get feedRefreshFailed;

  /// Row when the next page failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more events'**
  String get feedLoadMoreFailed;

  /// Status label of a card with free seats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} seat left} other{{count} seats left}}'**
  String feedCardSeatsLeft(int count);

  /// Status label of a full event (BRQ-03 A1).
  ///
  /// In en, this message translates to:
  /// **'Waitlist'**
  String get feedCardWaitlist;

  /// Status label of an event the viewer joined.
  ///
  /// In en, this message translates to:
  /// **'You\'re going'**
  String get feedCardGoing;

  /// Status label of an event the viewer asked to join.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get feedCardRequested;

  /// Status label with the viewer waitlist position.
  ///
  /// In en, this message translates to:
  /// **'Waitlist: #{position}'**
  String feedCardWaitlistPosition(int position);

  /// Status label of a cancelled event.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get feedCardCancelled;

  /// Participants including the organizer (D-4).
  ///
  /// In en, this message translates to:
  /// **'{participants} of {capacity} going'**
  String feedCardParticipants(int participants, int capacity);

  /// Organizer stats on a card (BRQ-02 R3).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} event} other{{count} events}} · attendance {rate}'**
  String feedCardOrganizerStats(int count, String rate);

  /// Attendance percent.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String feedCardAttendanceValue(int percent);

  /// Attendance before 3 recorded events.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get feedCardAttendanceNone;

  /// Commercial badge of the organizer (BRQ-02 R9).
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get feedCardCommercial;

  /// Title of the feed switch that orders events by start time only (BRQ-03 S2).
  ///
  /// In en, this message translates to:
  /// **'Non-personalized feed'**
  String get feedModeTitle;

  /// Description of the non-personalized feed switch.
  ///
  /// In en, this message translates to:
  /// **'Only by time, without your interests'**
  String get feedModeDescription;

  /// Label of the button that opens the filter sheet (BRQ-03 S3).
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersButton;

  /// Label of the filter button when {count} filters are active (S3 step 3).
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String filtersButtonCount(int count);

  /// Title of the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersSheetTitle;

  /// Title of the city group of the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get filtersCityTitle;

  /// Title of the interests group of the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get filtersInterestsTitle;

  /// Title of the date group of the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filtersDateTitle;

  /// Date filter: today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filtersDateToday;

  /// Date filter: tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get filtersDateTomorrow;

  /// Date filter: this weekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get filtersDateWeekend;

  /// Date filter: the person picks the dates.
  ///
  /// In en, this message translates to:
  /// **'Own dates'**
  String get filtersDateCustom;

  /// A range of own dates, for example 5 Dec – 8 Dec.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String filtersDateRange(String from, String to);

  /// Title of the date range picker.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get filtersDateRangeTitle;

  /// Apply button of the date range picker.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get filtersDateRangeApply;

  /// Cancel button of the date range picker.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get filtersDateRangeCancel;

  /// Title of the event language group.
  ///
  /// In en, this message translates to:
  /// **'Event language'**
  String get filtersLanguageTitle;

  /// Helper of the event language group.
  ///
  /// In en, this message translates to:
  /// **'You can choose several'**
  String get filtersLanguageHelper;

  /// Event language: Kazakh.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get filtersLanguageKk;

  /// Event language: Russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get filtersLanguageRu;

  /// Event language: English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get filtersLanguageEn;

  /// Title of the free seats group.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get filtersFreeSeatsTitle;

  /// Switch that hides full events (BRQ-03 AC5).
  ///
  /// In en, this message translates to:
  /// **'Has free seats'**
  String get filtersFreeSeatsLabel;

  /// Description of the free seats switch.
  ///
  /// In en, this message translates to:
  /// **'Full events are hidden.'**
  String get filtersFreeSeatsDescription;

  /// Button that clears all filters of the sheet.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filtersReset;

  /// Apply button while the number of matches is not known.
  ///
  /// In en, this message translates to:
  /// **'Show events'**
  String get filtersApply;

  /// Apply button with the live number of matches (S3 step 2).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Show {count} event} other{Show {count} events}}'**
  String filtersApplyCount(int count);

  /// Title when the cities and interests could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the filters'**
  String get filtersErrorTitle;

  /// Chip of the active free seats filter.
  ///
  /// In en, this message translates to:
  /// **'Has free seats'**
  String get filtersChipFreeSeats;

  /// Chip of the city filter when its name is not known.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get filtersChipCity;

  /// Chip of an interest filter when its name is not known.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get filtersChipInterest;

  /// Title of the feed when the filters match nothing (BRQ-03 A9).
  ///
  /// In en, this message translates to:
  /// **'No events match your filters'**
  String get feedFilteredEmptyTitle;

  /// Description of the filtered empty feed.
  ///
  /// In en, this message translates to:
  /// **'Change the filters or reset them.'**
  String get feedFilteredEmptyDescription;

  /// Action of the filtered empty feed.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get feedFiltersReset;

  /// Placeholder of the search bar (BRQ-03 S4).
  ///
  /// In en, this message translates to:
  /// **'Find an event, place or activity'**
  String get searchPlaceholder;

  /// Button beside the search field that closes the search screen.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get searchCancel;

  /// Header of the recent queries (S4 step 1).
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// Action that forgets all recent queries.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get searchClearHistory;

  /// Title of the frequent queries on the search panel (S4 step 1).
  ///
  /// In en, this message translates to:
  /// **'Frequent searches'**
  String get searchFrequentTitle;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Kok-Zhailau'**
  String get searchFrequentKokZhailau;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Medeu'**
  String get searchFrequentMedeu;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Hike'**
  String get searchFrequentHike;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Volleyball'**
  String get searchFrequentVolleyball;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Board games'**
  String get searchFrequentBoardGames;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get searchFrequentRun;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get searchFrequentYoga;

  /// A frequent query: shown as a chip and searched as text, so it is a word that event titles use.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get searchFrequentEnglish;

  /// Title when no event matches the query (BRQ-03 A4).
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get searchEmptyTitle;

  /// Description when no event matches the query.
  ///
  /// In en, this message translates to:
  /// **'Try other words.'**
  String get searchEmptyDescription;

  /// Description when no event matches the query and filters are active.
  ///
  /// In en, this message translates to:
  /// **'Try other words or reset the filters.'**
  String get searchEmptyFilteredDescription;

  /// Action that empties the search field (A4).
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Action that opens the event form (BRQ-03 S5, A11, A12).
  ///
  /// In en, this message translates to:
  /// **'Create an event'**
  String get feedCreateEvent;

  /// Action under a short feed that opens the filters (BRQ-03 S5).
  ///
  /// In en, this message translates to:
  /// **'Widen filters'**
  String get feedWidenFilters;

  /// Title of the block under a feed of fewer than 3 events (S5).
  ///
  /// In en, this message translates to:
  /// **'Not many events yet'**
  String get feedFewTitle;

  /// Description of the block under a short feed.
  ///
  /// In en, this message translates to:
  /// **'Start your own, or widen the filters to see more.'**
  String get feedFewDescription;

  /// Title of the block of a city with no upcoming events (A12).
  ///
  /// In en, this message translates to:
  /// **'Be the first'**
  String get feedBeFirstTitle;

  /// Description of the "Be the first" block.
  ///
  /// In en, this message translates to:
  /// **'There are no upcoming events in your city yet. Start one and others can join.'**
  String get feedBeFirstDescription;

  /// Title of the popular places of an empty city (A12).
  ///
  /// In en, this message translates to:
  /// **'Popular places'**
  String get popularPlacesTitle;

  /// Activity label of a popular place without events (A12, AC13).
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get popularPlacesNoEvents;

  /// Snackbar when saving an event from a feed card failed (BRQ-03 S1.4, A5).
  ///
  /// In en, this message translates to:
  /// **'Could not save the event. Try again.'**
  String get feedSaveFailedAdd;

  /// Snackbar when removing an event from saved on a feed card failed (BRQ-03 S1.4, A5).
  ///
  /// In en, this message translates to:
  /// **'Could not remove the event from saved. Try again.'**
  String get feedSaveFailedRemove;

  /// Greeting of the feed header from 05:00 to 11:59 (Asia/Almaty), BRQ-03 S1 step 6.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get feedGreetingMorning;

  /// Greeting of the feed header from 12:00 to 17:59.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get feedGreetingDay;

  /// Greeting of the feed header from 18:00 to 22:59.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get feedGreetingEvening;

  /// Greeting of the feed header from 23:00 to 04:59.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get feedGreetingNight;

  /// Title of the feed of a signed-in user.
  ///
  /// In en, this message translates to:
  /// **'Where to today?'**
  String get feedTitleUser;

  /// Title of the feed of a guest.
  ///
  /// In en, this message translates to:
  /// **'Find your people offline'**
  String get feedTitleGuest;

  /// First category chip of a signed-in user: no category chosen (S1 step 6).
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedChipForYou;

  /// First category chip of a guest: no category chosen.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedChipAll;

  /// Action of a section header that applies the date of the section as a filter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedAll;

  /// Subtitle of the popular places section.
  ///
  /// In en, this message translates to:
  /// **'Where people meet most often'**
  String get popularPlacesSubtitle;

  /// Activity label of a popular place with upcoming events.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} event} other{{count} events}}'**
  String popularPlacesEventsCount(int count);

  /// Title of the near you section (BRQ-03 S6).
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get feedNearYouTitle;

  /// Subtitle of the near you section with the district the person chose.
  ///
  /// In en, this message translates to:
  /// **'{district} · approximate'**
  String feedNearYouDistrict(String district);

  /// Subtitle of the near you section that uses the approximate position.
  ///
  /// In en, this message translates to:
  /// **'Based on your approximate location'**
  String get feedNearYouPoint;

  /// Subtitle of the near you section before a position or district is chosen.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show events in your district'**
  String get feedNearYouNothing;

  /// Action of the near you section that opens the district picker.
  ///
  /// In en, this message translates to:
  /// **'Change district'**
  String get feedNearYouChange;

  /// Action of the near you section that asks for the approximate position.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get feedNearYouShow;

  /// Snackbar after the near you selection changed.
  ///
  /// In en, this message translates to:
  /// **'Showing events near you'**
  String get feedNearYouApplied;

  /// Snackbar after the non-personalized feed was turned on (S2).
  ///
  /// In en, this message translates to:
  /// **'Non-personalized feed is on'**
  String get feedModeEnabled;

  /// Title of the banner shown while the non-personalized feed is on.
  ///
  /// In en, this message translates to:
  /// **'Feed by time'**
  String get feedModeBannerTitle;

  /// Message of the non-personalized feed banner.
  ///
  /// In en, this message translates to:
  /// **'Without your interests and activity: only the city and district.'**
  String get feedModeBannerMessage;

  /// Action of the non-personalized feed banner that turns the mode off.
  ///
  /// In en, this message translates to:
  /// **'Back to my feed'**
  String get feedModeBannerAction;

  /// Description of the block at the end of the feed (A11).
  ///
  /// In en, this message translates to:
  /// **'Didn\'t find yours? Bring people together yourself: it takes a minute.'**
  String get feedEndDescription;

  /// The greeting by the hour with the first name of the user.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String feedGreetingNamed(String greeting, String name);
}

class _ClientFeedLocalizationsDelegate
    extends LocalizationsDelegate<ClientFeedLocalizations> {
  const _ClientFeedLocalizationsDelegate();

  @override
  Future<ClientFeedLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientFeedLocalizations>(
      lookupClientFeedLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientFeedLocalizationsDelegate old) => false;
}

ClientFeedLocalizations lookupClientFeedLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientFeedLocalizationsEn();
    case 'kk':
      return ClientFeedLocalizationsKk();
    case 'ru':
      return ClientFeedLocalizationsRu();
  }

  throw FlutterError(
    'ClientFeedLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
