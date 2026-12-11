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

  /// Section title of the catalog place card.
  ///
  /// In en, this message translates to:
  /// **'Event place'**
  String get eventPagePlaceTitle;

  /// Section title of the meeting point map.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get eventPageMeetingPointTitle;

  /// Organizer name with the author role.
  ///
  /// In en, this message translates to:
  /// **'{name} · event author'**
  String eventPageOrganizerNameRole(String name);

  /// Meeting Point label.
  ///
  /// In en, this message translates to:
  /// **'Meeting point: {address}'**
  String eventPageMeetLabel(String address);

  /// Meeting Point label with its note.
  ///
  /// In en, this message translates to:
  /// **'Meeting point: {address} ({note})'**
  String eventPageMeetLabelNote(String address, String note);

  /// Event Location label.
  ///
  /// In en, this message translates to:
  /// **'Event: {address}'**
  String eventPageVisitLabel(String address);

  /// Button that opens the route in 2GIS or the device map app.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get eventPageRoute;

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

  /// Event editor (BRQ-04): New event
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventEditorTitle;

  /// Event editor (BRQ-04): Opening the editor
  ///
  /// In en, this message translates to:
  /// **'Opening the editor'**
  String get eventEditorLoadingTitle;

  /// Event editor (BRQ-04): Continue draft
  ///
  /// In en, this message translates to:
  /// **'Continue draft'**
  String get eventEditorContinueDraft;

  /// Event editor (BRQ-04): New event
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventEditorNewEvent;

  /// Event editor (BRQ-04): Public
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get eventEditorVisibilityPublic;

  /// Event editor (BRQ-04): Private
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get eventEditorVisibilityPrivate;

  /// Event editor (BRQ-04): Title
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventEditorTitleLabel;

  /// Event editor (BRQ-04): Description
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventEditorDescriptionLabel;

  /// Event editor (BRQ-04): Category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get eventEditorCategoryLabel;

  /// Event editor (BRQ-04): No categories yet
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get eventEditorCategoriesEmpty;

  /// Event editor (BRQ-04): The categories did not load. What you entered is saved.
  ///
  /// In en, this message translates to:
  /// **'The categories did not load. What you entered is saved.'**
  String get eventEditorCategoriesFailed;

  /// Event editor (BRQ-04): Start time
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get eventEditorStartTime;

  /// Event editor (BRQ-04): End time
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get eventEditorEndTime;

  /// Event editor (BRQ-04): Almaty (UTC+5)
  ///
  /// In en, this message translates to:
  /// **'Almaty (UTC+5)'**
  String get eventEditorTimezone;

  /// Event editor (BRQ-04): Capacity
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get eventEditorCapacityLabel;

  /// Event editor (BRQ-04): At least 2: you and at least one participant
  ///
  /// In en, this message translates to:
  /// **'At least 2: you and at least one participant'**
  String get eventEditorCapacityHelper;

  /// Event editor (BRQ-04): How participants join
  ///
  /// In en, this message translates to:
  /// **'How participants join'**
  String get eventEditorJoinPolicyLabel;

  /// Event editor (BRQ-04): Open
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get eventEditorJoinOpen;

  /// Event editor (BRQ-04): By request
  ///
  /// In en, this message translates to:
  /// **'By request'**
  String get eventEditorJoinApproval;

  /// Event editor (BRQ-04): People join at once while there are seats
  ///
  /// In en, this message translates to:
  /// **'People join at once while there are seats'**
  String get eventEditorJoinOpenDescription;

  /// Event editor (BRQ-04): You approve every participant
  ///
  /// In en, this message translates to:
  /// **'You approve every participant'**
  String get eventEditorJoinApprovalDescription;

  /// Event editor (BRQ-04): When
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get eventEditorSectionWhen;

  /// Event editor (BRQ-04): Where
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get eventEditorSectionWhere;

  /// Event editor (BRQ-04): Who can join
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get eventEditorSectionWho;

  /// Event editor (BRQ-04): Extras
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get eventEditorSectionExtra;

  /// Event editor (BRQ-04): For public events for two you approve the participant yourself. The event will b…
  ///
  /// In en, this message translates to:
  /// **'For public events for two you approve the participant yourself. The event will be reviewed before publication.'**
  String get eventEditorJoinAdjusted;

  /// Event editor (BRQ-04): Event languages
  ///
  /// In en, this message translates to:
  /// **'Event languages'**
  String get eventEditorLanguagesLabel;

  /// Event editor (BRQ-04): Русский
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get eventEditorLanguageRu;

  /// Event editor (BRQ-04): Қазақша
  ///
  /// In en, this message translates to:
  /// **'Қазақша'**
  String get eventEditorLanguageKk;

  /// Event editor (BRQ-04): English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get eventEditorLanguageEn;

  /// Event editor (BRQ-04): Other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventEditorLanguageOther;

  /// Event editor (BRQ-04): Participation restriction
  ///
  /// In en, this message translates to:
  /// **'Participation restriction'**
  String get eventEditorRestrictionCheckbox;

  /// Event editor (BRQ-04): Age from 18 or women / men only, with a justification
  ///
  /// In en, this message translates to:
  /// **'Age from 18 or women / men only, with a justification'**
  String get eventEditorRestrictionDescription;

  /// Event editor (BRQ-04): Minimum age
  ///
  /// In en, this message translates to:
  /// **'Minimum age'**
  String get eventEditorAgeMinLabel;

  /// Event editor (BRQ-04): Maximum age (optional)
  ///
  /// In en, this message translates to:
  /// **'Maximum age (optional)'**
  String get eventEditorAgeMaxLabel;

  /// Event editor (BRQ-04): Why the restriction
  ///
  /// In en, this message translates to:
  /// **'Why the restriction'**
  String get eventEditorJustificationLabel;

  /// Event editor (BRQ-04): Choose from the list
  ///
  /// In en, this message translates to:
  /// **'Choose from the list'**
  String get eventEditorJustificationPlaceholder;

  /// Event editor (BRQ-04): Comfort and trust within the group
  ///
  /// In en, this message translates to:
  /// **'Comfort and trust within the group'**
  String get eventEditorJustificationComfort;

  /// Event editor (BRQ-04): An age-appropriate activity
  ///
  /// In en, this message translates to:
  /// **'An age-appropriate activity'**
  String get eventEditorJustificationAge;

  /// Event editor (BRQ-04): A venue or legal requirement
  ///
  /// In en, this message translates to:
  /// **'A venue or legal requirement'**
  String get eventEditorJustificationVenue;

  /// Event editor (BRQ-04): Skill level
  ///
  /// In en, this message translates to:
  /// **'Skill level'**
  String get eventEditorSkillLabel;

  /// Event editor (BRQ-04): Not set
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get eventEditorSkillPlaceholder;

  /// Event editor (BRQ-04): Any level
  ///
  /// In en, this message translates to:
  /// **'Any level'**
  String get eventEditorSkillAny;

  /// Event editor (BRQ-04): Beginner
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get eventEditorSkillBeginner;

  /// Event editor (BRQ-04): Intermediate
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get eventEditorSkillIntermediate;

  /// Event editor (BRQ-04): Advanced
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get eventEditorSkillAdvanced;

  /// Event editor (BRQ-04): Equipment
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get eventEditorEquipmentLabel;

  /// Event editor (BRQ-04): For example, trainers and water
  ///
  /// In en, this message translates to:
  /// **'For example, trainers and water'**
  String get eventEditorEquipmentPlaceholder;

  /// Event editor (BRQ-04): From…
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max} characters'**
  String eventEditorErrorLength(int min, int max);

  /// Event editor (BRQ-04): This time has already passed
  ///
  /// In en, this message translates to:
  /// **'This time has already passed'**
  String get eventEditorErrorStartInPast;

  /// Event editor (BRQ-04): The end must be later than the start
  ///
  /// In en, this message translates to:
  /// **'The end must be later than the start'**
  String get eventEditorErrorEndBeforeStart;

  /// Event editor (BRQ-04): At least 2 people: you and one more
  ///
  /// In en, this message translates to:
  /// **'At least 2 people: you and one more'**
  String get eventEditorErrorCapacity;

  /// Event editor (BRQ-04): The minimum is 18
  ///
  /// In en, this message translates to:
  /// **'The minimum is 18'**
  String get eventEditorErrorAgeBelowAdult;

  /// Event editor (BRQ-04): The maximum cannot be below the minimum
  ///
  /// In en, this message translates to:
  /// **'The maximum cannot be below the minimum'**
  String get eventEditorErrorAgeRange;

  /// Event editor (BRQ-04): Choose a justification: the event cannot be published without it
  ///
  /// In en, this message translates to:
  /// **'Choose a justification: the event cannot be published without it'**
  String get eventEditorErrorJustification;

  /// Event editor (BRQ-04): Choose who can join or remove the restriction
  ///
  /// In en, this message translates to:
  /// **'Choose who can join or remove the restriction'**
  String get eventEditorErrorRestrictionEmpty;

  /// Title of the place picker (BRQ-04 S7).
  ///
  /// In en, this message translates to:
  /// **'Event location'**
  String get eventPlaceTitle;

  /// Action that opens the address entry (BRQ-04 S7.5).
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get eventPlaceEnterAddress;

  /// Label of the place search field.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get eventPlaceSearchLabel;

  /// Filter chip: places that fit the event category.
  ///
  /// In en, this message translates to:
  /// **'Fits my category'**
  String get eventPlaceFitsCategory;

  /// Group of mountains, trails, parks and lakes.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get eventPlaceGroupNature;

  /// Group of cafes, anticafes, halls and studios.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get eventPlaceGroupVenues;

  /// Title when no place matches.
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get eventPlaceEmptyTitle;

  /// Description when no place matches.
  ///
  /// In en, this message translates to:
  /// **'Try another name or enter an address.'**
  String get eventPlaceEmptyDescription;

  /// Title when the catalog failed (BRQ-04 A21).
  ///
  /// In en, this message translates to:
  /// **'Places did not load'**
  String get eventPlaceErrorTitle;

  /// Description when the catalog failed.
  ///
  /// In en, this message translates to:
  /// **'You can still enter an address.'**
  String get eventPlaceErrorDescription;

  /// Retry action.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventPlaceRetry;

  /// Number of upcoming meetups at the place.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No meetups yet} =1{1 meetup} other{{count} meetups}}'**
  String eventPlaceUpcoming(int count);

  /// Category chip of the place picker that lists every place.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eventPlaceAllCategories;

  /// What the Nature group holds (BRQ-04 S7.1).
  ///
  /// In en, this message translates to:
  /// **'Mountains, trails, parks, lakes'**
  String get eventPlaceGroupNatureHint;

  /// What the Venues group holds (BRQ-04 S7.1).
  ///
  /// In en, this message translates to:
  /// **'Cafés, anticafés, studios, halls'**
  String get eventPlaceGroupVenuesHint;

  /// How many places a name search found.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place found} other{{count} places found}}'**
  String eventPlaceFound(int count);

  /// Under the results of a name search (BRQ-04 S7.5).
  ///
  /// In en, this message translates to:
  /// **'Can\'t find the place? Tap “Enter address”: the event will show the address without a place card.'**
  String get eventPlaceNotInCatalog;

  /// No places in the chosen category.
  ///
  /// In en, this message translates to:
  /// **'Choose “All” or enter an address.'**
  String get eventPlaceEmptyCategoryDescription;

  /// The place picker could not load (BRQ-04 A21).
  ///
  /// In en, this message translates to:
  /// **'The place catalog did not load'**
  String get eventPlaceCatalogErrorTitle;

  /// The place picker could not load; the address entry stays available (BRQ-04 A21).
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. You can enter an address with the button below.'**
  String get eventPlaceCatalogErrorDescription;

  /// Number of upcoming meetups on a place card of the picker.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No meetups yet} =1{1 meetup here} other{{count} meetups here}}'**
  String eventPlaceMeetupsHere(int count);

  /// Title of the address entry (BRQ-04 S7.5).
  ///
  /// In en, this message translates to:
  /// **'Event address'**
  String get eventPlaceAddressTitle;

  /// Title of the page with every popular place, opened from the feed (BRQ-03 S1).
  ///
  /// In en, this message translates to:
  /// **'Popular places'**
  String get eventPlacePopularTitle;

  /// No places match the name, on the page opened from the feed.
  ///
  /// In en, this message translates to:
  /// **'Try another name.'**
  String get eventPlaceBrowseEmptyDescription;

  /// No places in the category, on the page opened from the feed.
  ///
  /// In en, this message translates to:
  /// **'Choose “All” or another category.'**
  String get eventPlaceBrowseEmptyCategoryDescription;

  /// The catalog could not load, on the page opened from the feed.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get eventPlaceBrowseErrorDescription;

  /// Opening hours of the event date, for example "Open 10:00–22:00".
  ///
  /// In en, this message translates to:
  /// **'Open {hours}'**
  String eventPlaceHoursOpen(String hours);

  /// The place is closed on the event date.
  ///
  /// In en, this message translates to:
  /// **'Closed on this date'**
  String get eventPlaceClosedOnDate;

  /// The place has no hours for the date.
  ///
  /// In en, this message translates to:
  /// **'Hours not specified'**
  String get eventPlaceHoursUnknown;

  /// Date of the last check of the hours (never "verified").
  ///
  /// In en, this message translates to:
  /// **'As of {date}'**
  String eventPlaceAsOf(String date);

  /// Nature place that needs a pass.
  ///
  /// In en, this message translates to:
  /// **'Pass required'**
  String get eventPlacePassRequired;

  /// Title of the place details.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get eventPlaceDetailTitle;

  /// Chooses the place as the Event Location (BRQ-04 S7.4).
  ///
  /// In en, this message translates to:
  /// **'Choose this place'**
  String get eventPlaceChoose;

  /// Heading of the access rules of a nature place (BRQ-04 S7.3).
  ///
  /// In en, this message translates to:
  /// **'Access rules'**
  String get eventPlaceAccessRules;

  /// Access rule: when the place is open.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get eventPlaceSeason;

  /// Access rule: how one enters (fee, ticket office).
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get eventPlaceEntry;

  /// Access rule: whether a park pass is needed.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get eventPlacePass;

  /// Value of the Pass row: a pass is needed.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get eventPlacePassNeeded;

  /// Value of the Pass row: no pass is needed.
  ///
  /// In en, this message translates to:
  /// **'Not required'**
  String get eventPlacePassNotNeeded;

  /// Action of a place page opened from the feed: starts an event at this place (BRQ-03 A12, AC13).
  ///
  /// In en, this message translates to:
  /// **'Create an event here'**
  String get eventPlaceCreateHere;

  /// Section title of the place page: the upcoming events at the place (BRQ-04 R24).
  ///
  /// In en, this message translates to:
  /// **'Upcoming meetups here'**
  String get eventPlaceEventsTitle;

  /// Status of an event card without free seats (BRQ-03 A1).
  ///
  /// In en, this message translates to:
  /// **'Waitlist'**
  String get eventPlaceEventWaitlist;

  /// Status of an event card whose viewer is on the waitlist.
  ///
  /// In en, this message translates to:
  /// **'Waitlist: #{position}'**
  String eventPlaceEventWaitlistPosition(int position);

  /// Public stats of the organizer on an event card: events created and the attendance rate or a dash (BRQ-02 R3).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} event} other{{count} events}} · attendance {rate}'**
  String eventPlaceEventOrganizerStats(int count, String rate);

  /// Title when the page of a place failed to load.
  ///
  /// In en, this message translates to:
  /// **'The place did not load'**
  String get eventPlacePageErrorTitle;

  /// Description when the page of a place failed to load.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get eventPlacePageErrorDescription;

  /// Heading of the directions.
  ///
  /// In en, this message translates to:
  /// **'How to get there'**
  String get eventPlaceHowToGet;

  /// Heading of the tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get eventPlaceTips;

  /// Heading of the weekly hours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get eventPlaceWeeklyHours;

  /// A weekday without opening hours.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get eventPlaceDayClosed;

  /// Event editor (BRQ-04): The place is closed at this time
  ///
  /// In en, this message translates to:
  /// **'The place is closed at this time'**
  String get eventPlaceClosedAtTime;

  /// Label of the address search field.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get eventPlaceAddressLabel;

  /// Placeholder of the address search field.
  ///
  /// In en, this message translates to:
  /// **'Street, building or landmark'**
  String get eventPlaceAddressHint;

  /// Title when the address search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No addresses found'**
  String get eventPlaceAddressNoResults;

  /// Title when the geocoder failed (BRQ-14 AC9).
  ///
  /// In en, this message translates to:
  /// **'Address search is unavailable'**
  String get eventPlaceAddressUnavailableTitle;

  /// Description when the geocoder failed.
  ///
  /// In en, this message translates to:
  /// **'You can save the address as you typed it.'**
  String get eventPlaceAddressUnavailableDescription;

  /// Saves the typed address without a map point.
  ///
  /// In en, this message translates to:
  /// **'Use this address'**
  String get eventPlaceUseTyped;

  /// Event editor (BRQ-04): The map point is not set yet
  ///
  /// In en, this message translates to:
  /// **'The map point is not set yet'**
  String get eventEditorLocationNoPoint;

  /// Event editor (BRQ-04): Meeting point
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get eventEditorMeetingPointLabel;

  /// Event editor (BRQ-04): Photos
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get eventEditorPhotosLabel;

  /// Event editor (BRQ-04): Add photo
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get eventEditorPhotosAdd;

  /// Event editor (BRQ-04): Photo description
  ///
  /// In en, this message translates to:
  /// **'Photo description'**
  String get eventEditorPhotosAltLabel;

  /// Event editor (BRQ-04): Optional · one description for all photos
  ///
  /// In en, this message translates to:
  /// **'Optional · one description for all photos'**
  String get eventEditorPhotosAltHelper;

  /// Event editor (BRQ-04): Remove photo
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get eventEditorPhotoRemove;

  /// Event editor (BRQ-04): The file is over 10 MB
  ///
  /// In en, this message translates to:
  /// **'The file is over 10 MB'**
  String get eventEditorPhotoTooLarge;

  /// Event editor (BRQ-04): Only JPEG, PNG and HEIC are accepted
  ///
  /// In en, this message translates to:
  /// **'Only JPEG, PNG and HEIC are accepted'**
  String get eventEditorPhotoUnsupported;

  /// Event editor (BRQ-04): The photo was not accepted and will not be added
  ///
  /// In en, this message translates to:
  /// **'The photo was not accepted and will not be added'**
  String get eventEditorPhotoUnreadable;

  /// Event editor (BRQ-04): Publish
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get eventEditorPublish;

  /// Event editor (BRQ-04): You cannot publish events now
  ///
  /// In en, this message translates to:
  /// **'You cannot publish events now'**
  String get eventEditorRestrictedTitle;

  /// Event editor (BRQ-04): Organizing events is restricted on your account. The draft is saved.
  ///
  /// In en, this message translates to:
  /// **'Organizing events is restricted on your account. The draft is saved.'**
  String get eventEditorRestrictedDescription;

  /// Event editor (BRQ-04): Appeal
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get eventEditorRestrictedAppeal;

  /// Event editor (BRQ-04): Close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get eventEditorRestrictedClose;

  /// Event editor (BRQ-04): Rule P19
  ///
  /// In en, this message translates to:
  /// **'Rule P19'**
  String get eventEditorProhibitedTitle;

  /// Event editor (BRQ-04): Kezin is not for dating or meetups with intimate purposes. Change the descriptio…
  ///
  /// In en, this message translates to:
  /// **'Kezin is not for dating or meetups with intimate purposes. Change the description to continue.'**
  String get eventEditorProhibitedDescription;

  /// Event editor (BRQ-04): A photo was not accepted. Remove it and add it again.
  ///
  /// In en, this message translates to:
  /// **'A photo was not accepted. Remove it and add it again.'**
  String get eventEditorPhotoInvalid;

  /// Event editor (BRQ-04): Choose an address from the search to set the map point
  ///
  /// In en, this message translates to:
  /// **'Choose an address from the search to set the map point'**
  String get eventEditorErrorPointMissing;

  /// Label of an event waiting for the moderator (BRQ-04 S4, AC9).
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get eventPageUnderReview;

  /// Label of an event the moderator declined (BRQ-04 S4.2).
  ///
  /// In en, this message translates to:
  /// **'Returned to draft'**
  String get eventPageReturnedToDraft;

  /// The moderator's reason of a returned event.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String eventPageReturnReason(String reason);

  /// Join button of the event page (BRQ-05 S1, S2).
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get eventActionJoin;

  /// Waitlist button of a full event (BRQ-05 S3).
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get eventActionJoinWaitlist;

  /// Hint above the waitlist button of a full Open event.
  ///
  /// In en, this message translates to:
  /// **'No seats left. You can join the waitlist.'**
  String get eventActionFullHint;

  /// Status of a participant (BRQ-05 S1).
  ///
  /// In en, this message translates to:
  /// **'You are going'**
  String get eventActionGoing;

  /// Status of a pending join request (BRQ-05 S2).
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get eventActionRequested;

  /// Status of a waitlisted person (BRQ-05 S3).
  ///
  /// In en, this message translates to:
  /// **'You are on the waitlist'**
  String get eventActionWaitlisted;

  /// Status of a waitlisted person with the position (BRQ-05 S3 step 1).
  ///
  /// In en, this message translates to:
  /// **'You are on the waitlist, position {position}'**
  String eventActionWaitlistedPosition(int position);

  /// Shown instead of Join when the viewer does not meet the age or gender restriction (BRQ-05 A2, AC3).
  ///
  /// In en, this message translates to:
  /// **'This event is not open to your profile.'**
  String get eventActionRestricted;

  /// The same with the restriction label.
  ///
  /// In en, this message translates to:
  /// **'This event is not open to your profile: {restriction}'**
  String eventActionRestrictedWith(String restriction);

  /// Notice for a viewer under the reliability restriction (BRQ-05 A3, R10).
  ///
  /// In en, this message translates to:
  /// **'Joining this event needs the Organizer\'s approval. {reason}'**
  String eventActionRestrictionNotice(String reason);

  /// Opens the appeal of the restriction (BRQ-05 R10).
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get eventActionAppeal;

  /// Dialog title when a gender-restricted event needs a declared gender (Q-GENDER).
  ///
  /// In en, this message translates to:
  /// **'Which gender should we note?'**
  String get eventActionGenderTitle;

  /// Dialog text of the gender question.
  ///
  /// In en, this message translates to:
  /// **'This event is for one gender. Your answer stays private and is never shown to anyone.'**
  String get eventActionGenderDescription;

  /// Gender option.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get eventActionGenderFemale;

  /// Gender option.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get eventActionGenderMale;

  /// Retry action of the snackbar after a join that did not reach the server (BRQ-05 A12).
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get eventActionRetry;

  /// Snackbar when Join found no free seat (BRQ-05 A9).
  ///
  /// In en, this message translates to:
  /// **'The event just filled up. You can join the waitlist.'**
  String get eventActionErrorFull;

  /// Snackbar when Join was refused for the age or gender restriction (BRQ-05 A2).
  ///
  /// In en, this message translates to:
  /// **'You do not meet the restriction of this event.'**
  String get eventActionErrorRestriction;

  /// Snackbar when the event is not joinable (started, cancelled or frozen).
  ///
  /// In en, this message translates to:
  /// **'You cannot join this event now.'**
  String get eventActionErrorNotJoinable;

  /// Snackbar when attendance confirmation is refused because the confirmation window is not open or already closed.
  ///
  /// In en, this message translates to:
  /// **'You can confirm only within 24 hours before the start.'**
  String get eventActionErrorConfirmationWindow;

  /// Snackbar when the organizer tried to join.
  ///
  /// In en, this message translates to:
  /// **'You organize this event.'**
  String get eventActionErrorOrganizer;

  /// Snackbar when a Private Event needs a join right.
  ///
  /// In en, this message translates to:
  /// **'This is a private event. You need an invitation or its link.'**
  String get eventActionErrorJoinRight;

  /// Snackbar when the server still wants the phone or the acknowledgment.
  ///
  /// In en, this message translates to:
  /// **'Finish the phone and agreement steps to join.'**
  String get eventActionErrorGate;

  /// Snackbar when the state moved on.
  ///
  /// In en, this message translates to:
  /// **'Your status changed. The page is updated.'**
  String get eventActionErrorStateChanged;

  /// Snackbar when the event is unavailable; it never says why (BRQ-05 A4).
  ///
  /// In en, this message translates to:
  /// **'This event is not available.'**
  String get eventActionErrorUnavailable;

  /// Snackbar for any other failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get eventActionErrorGeneric;

  /// Snackbar when the action did not reach the server (BRQ-05 A12).
  ///
  /// In en, this message translates to:
  /// **'No connection. Nothing was sent.'**
  String get eventActionErrorOffline;

  /// The pending join action in the sentence "Continue with <label>?" after sign-in (BRQ-01 S2, AC4).
  ///
  /// In en, this message translates to:
  /// **'joining this event'**
  String get pendingJoinLabel;

  /// Prompt after sign-in when the event filled up meanwhile (BRQ-01 A3, AC5).
  ///
  /// In en, this message translates to:
  /// **'The event is full. Join the waitlist?'**
  String get pendingJoinFullTitle;

  /// Confirms the waitlist join of the resume prompt.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get pendingJoinFullConfirm;

  /// Declines the waitlist join of the resume prompt.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pendingJoinFullCancel;

  /// Cancels the viewer's pending join request on the event page (BRQ-05 S2 step 3, AC15).
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get eventActionCancelRequest;

  /// Event editor (BRQ-04): Edit event
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEditTitle;

  /// Event editor (BRQ-04): Save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventEditorSave;

  /// Event editor (BRQ-04): Saved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get eventEditorSaved;

  /// Event editor (BRQ-04): Saved. The event is hidden until a moderator reviews the new text.
  ///
  /// In en, this message translates to:
  /// **'Saved. The event is hidden until a moderator reviews the new text.'**
  String get eventEditorSavedHidden;

  /// Event editor (BRQ-04): Save the changes?
  ///
  /// In en, this message translates to:
  /// **'Save the changes?'**
  String get eventEditNoticeTitle;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{People who joined and people on the waitlist will be notified of the changes.} one{{count} participant and people on the waitlist will be notified of the changes.} other{{count} participants and people on the waitlist will be notified of the changes.}} Confirmations will be reset, and for 24 hours people can leave without consequences.'**
  String eventEditNoticeDescription(int count);

  /// Event editor (BRQ-04): Save and notify
  ///
  /// In en, this message translates to:
  /// **'Save and notify'**
  String get eventEditNoticeConfirm;

  /// Event editor (BRQ-04): The capacity cannot be less than the number of people who joined.
  ///
  /// In en, this message translates to:
  /// **'The capacity cannot be less than the number of people who joined.'**
  String get eventEditErrorCapacity;

  /// Event editor (BRQ-04): A restriction cannot be added once people joined. Cancel the event and create it…
  ///
  /// In en, this message translates to:
  /// **'A restriction cannot be added once people joined. Cancel the event and create it again.'**
  String get eventEditErrorRestriction;

  /// Event editor (BRQ-04): This event can no longer be changed.
  ///
  /// In en, this message translates to:
  /// **'This event can no longer be changed.'**
  String get eventEditErrorNotEditable;

  /// Event editor (BRQ-04): The event did not load
  ///
  /// In en, this message translates to:
  /// **'The event did not load'**
  String get eventEditLoadErrorTitle;

  /// Event editor (BRQ-04): Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get eventEditLoadRetry;

  /// Button of the author's menu on the event page (BRQ-04 S8).
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get eventActionsButton;

  /// Title of the author's menu sheet.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get eventActionsTitle;

  /// Row of the author's menu: edit the event.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get eventActionEdit;

  /// Label of a hidden event the author sees (BRQ-04 A16).
  ///
  /// In en, this message translates to:
  /// **'Hidden until reviewed'**
  String get eventPageHidden;

  /// Leaves the waitlist of the event (BRQ-05 S3, 4.6).
  ///
  /// In en, this message translates to:
  /// **'Leave waitlist'**
  String get eventActionLeaveWaitlist;

  /// Confirms attendance inside the 24 h window (BRQ-05 S4, R7).
  ///
  /// In en, this message translates to:
  /// **'I\'m coming'**
  String get eventActionConfirm;

  /// Confirms again after the Organizer changed the details (BRQ-05 A8).
  ///
  /// In en, this message translates to:
  /// **'Confirm again: I\'m coming'**
  String get eventActionReconfirm;

  /// Hint above the re-confirm button (BRQ-05 A8).
  ///
  /// In en, this message translates to:
  /// **'The Organizer changed the date, time or place. Please confirm again.'**
  String get eventActionReconfirmHint;

  /// Status of a participant who confirmed attendance (BRQ-05 S4 step 2).
  ///
  /// In en, this message translates to:
  /// **'You are going, confirmed'**
  String get eventActionGoingConfirmed;

  /// Title of the confirmation asked right after a join less than 24 h before the start (BRQ-05 A9).
  ///
  /// In en, this message translates to:
  /// **'Are you coming?'**
  String get eventActionConfirmPromptTitle;

  /// Description of the confirmation prompt.
  ///
  /// In en, this message translates to:
  /// **'The event starts within 24 hours. Let the Organizer know you are coming.'**
  String get eventActionConfirmPromptDescription;

  /// Postpones the confirmation; it stays available on the page.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get eventActionConfirmLater;

  /// Leaves the event the viewer is going to (BRQ-05 S5).
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get eventActionLeave;

  /// Title of the leave dialog (BRQ-05 S5 step 1).
  ///
  /// In en, this message translates to:
  /// **'Leave this event?'**
  String get eventLeaveTitle;

  /// Consequence of leaving in the leave dialog.
  ///
  /// In en, this message translates to:
  /// **'Your seat goes to someone else.'**
  String get eventLeaveSeatFreed;

  /// Late withdrawal warning of the leave dialog (BRQ-05 S5 step 2, R9).
  ///
  /// In en, this message translates to:
  /// **'The event starts in less than 2 hours. Leaving now is recorded privately as a late withdrawal.'**
  String get eventLeaveLateWithdrawal;

  /// Leaving after an organizer change has no impact (BRQ-05 A8, AC12).
  ///
  /// In en, this message translates to:
  /// **'The Organizer changed the event recently, so leaving has no impact on your record.'**
  String get eventLeaveNoImpact;

  /// Extra line for a Private Event (BRQ-05 A11).
  ///
  /// In en, this message translates to:
  /// **'The address, the participant list and the chat disappear for you at once.'**
  String get eventLeavePrivateNote;

  /// Confirms leaving.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get eventLeaveConfirm;

  /// Keeps the seat.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get eventLeaveCancel;

  /// The Chat entry of the event page for the Organizer and joined participants (BRQ-09 S1).
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get eventPageChatEntry;

  /// Title of the private link screen (BRQ-07 S3).
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get privateLinkTitle;

  /// Error state title.
  ///
  /// In en, this message translates to:
  /// **'Could not load the link'**
  String get privateLinkLoadErrorTitle;

  /// Error state description.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get privateLinkLoadErrorDescription;

  /// Retry of the error state.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get privateLinkRetry;

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'No invite link yet'**
  String get privateLinkEmptyTitle;

  /// Empty state description.
  ///
  /// In en, this message translates to:
  /// **'Create a link and send it to the people you want to invite. It works until the event starts.'**
  String get privateLinkEmptyDescription;

  /// Creates the link.
  ///
  /// In en, this message translates to:
  /// **'Create link'**
  String get privateLinkCreate;

  /// Effective end of the link.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}, {time}'**
  String privateLinkValidUntil(DateTime date, DateTime time);

  /// Joins through the link, no limit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one has joined with it yet} =1{1 person joined with it} other{{count} people joined with it}}'**
  String privateLinkUses(int count);

  /// Joins through the link with a limit.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} joins used'**
  String privateLinkUsesOf(int count, int max);

  /// Opens the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get privateLinkShare;

  /// Copies the link.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get privateLinkCopy;

  /// Snackbar after copying.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get privateLinkCopied;

  /// Optional expiry date field.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get privateLinkExpiryLabel;

  /// Helper of the expiry date.
  ///
  /// In en, this message translates to:
  /// **'Optional. The link never works after the event starts.'**
  String get privateLinkExpiryHelper;

  /// Confirm of the date picker.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get privateLinkPickerConfirm;

  /// Use limit field.
  ///
  /// In en, this message translates to:
  /// **'Number of joins'**
  String get privateLinkMaxUsesLabel;

  /// Helper of the use limit.
  ///
  /// In en, this message translates to:
  /// **'0 means no limit.'**
  String get privateLinkMaxUsesHelper;

  /// Saves the expiry date and use limit.
  ///
  /// In en, this message translates to:
  /// **'Save limits'**
  String get privateLinkSaveLimits;

  /// Regenerates the link.
  ///
  /// In en, this message translates to:
  /// **'Create a new link'**
  String get privateLinkRegenerate;

  /// Dialog title.
  ///
  /// In en, this message translates to:
  /// **'Create a new link?'**
  String get privateLinkRegenerateTitle;

  /// Dialog description.
  ///
  /// In en, this message translates to:
  /// **'The old link stops working at once.'**
  String get privateLinkRegenerateDescription;

  /// Revokes the link.
  ///
  /// In en, this message translates to:
  /// **'Revoke link'**
  String get privateLinkRevoke;

  /// Dialog title.
  ///
  /// In en, this message translates to:
  /// **'Revoke the link?'**
  String get privateLinkRevokeTitle;

  /// Dialog description.
  ///
  /// In en, this message translates to:
  /// **'The link stops working at once. You can create a new one later.'**
  String get privateLinkRevokeDescription;

  /// Dismisses the dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get privateLinkCancel;

  /// Refusal PRIVATE_LINK_EXPIRY_INVALID.
  ///
  /// In en, this message translates to:
  /// **'The expiry date must be in the future and before the event starts.'**
  String get privateLinkErrorExpiry;

  /// Refusal PRIVATE_LINK_MAX_USES_BELOW_USES.
  ///
  /// In en, this message translates to:
  /// **'The limit cannot be lower than the number of people who already joined.'**
  String get privateLinkErrorMaxUses;

  /// Refusal after the event started.
  ///
  /// In en, this message translates to:
  /// **'The event has started, so its link can no longer be changed.'**
  String get privateLinkErrorStarted;

  /// No network.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get privateLinkErrorOffline;

  /// Any other failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get privateLinkErrorGeneric;

  /// Last, destructive row of the author's menu (BRQ-04 S8, R15).
  ///
  /// In en, this message translates to:
  /// **'Cancel the event'**
  String get eventCancelAction;

  /// Title of the cancellation dialog (BRQ-04 S3.1).
  ///
  /// In en, this message translates to:
  /// **'Cancel the event?'**
  String get eventCancelTitle;

  /// Description of the cancellation dialog (BRQ-04 A6, A10).
  ///
  /// In en, this message translates to:
  /// **'Choose a reason. People who joined or wait are notified. If nobody joined, or nobody besides you confirmed, it is not counted in your reputation.'**
  String get eventCancelDescription;

  /// Cancel reason.
  ///
  /// In en, this message translates to:
  /// **'Weather or force majeure'**
  String get eventCancelReasonWeather;

  /// Cancel reason.
  ///
  /// In en, this message translates to:
  /// **'Not enough participants'**
  String get eventCancelReasonNotEnough;

  /// Cancel reason.
  ///
  /// In en, this message translates to:
  /// **'I cannot attend'**
  String get eventCancelReasonCannotAttend;

  /// Cancel reason.
  ///
  /// In en, this message translates to:
  /// **'Venue unavailable'**
  String get eventCancelReasonVenue;

  /// Cancel reason that needs text.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventCancelReasonOther;

  /// Label of the text of the reason Other.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get eventCancelTextLabel;

  /// Submit of the cancellation dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel the event'**
  String get eventCancelSubmit;

  /// Closes the cancellation dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep the event'**
  String get eventCancelKeep;

  /// Snackbar after a cancellation.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get eventCancelDone;

  /// Snackbar when the cancellation is not counted (BRQ-04 AC8).
  ///
  /// In en, this message translates to:
  /// **'Event cancelled. It is not counted in your reputation.'**
  String get eventCancelNotCounted;

  /// Refusal when the event is already cancelled or over.
  ///
  /// In en, this message translates to:
  /// **'This event can no longer be cancelled.'**
  String get eventCancelNotCancellable;

  /// Section title of the members list for the Organizer and participants (BRQ-05 S6).
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get eventMembersTitle;

  /// Caption of the Organizer's row in the members list.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get eventMembersOrganizer;

  /// Loading text of the members list.
  ///
  /// In en, this message translates to:
  /// **'Loading participants'**
  String get eventMembersLoading;

  /// Loads the next page of the members list.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get eventMembersShowMore;

  /// Share action in the app bar of the event page (BRQ-07 S1).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get eventShare;

  /// A member of a Private Event without a link (BRQ-07 A1).
  ///
  /// In en, this message translates to:
  /// **'Ask the organizer for an invite'**
  String get eventShareAskOrganizer;

  /// Dialog title for the organizer of a Private Event without a link.
  ///
  /// In en, this message translates to:
  /// **'No invite link yet'**
  String get eventShareNoLinkTitle;

  /// Dialog description.
  ///
  /// In en, this message translates to:
  /// **'Create a link to share this private event.'**
  String get eventShareNoLinkDescription;

  /// Opens the private link screen.
  ///
  /// In en, this message translates to:
  /// **'Create link'**
  String get eventShareCreateLink;

  /// Organizer button that opens the QR code of the event (BRQ-06 S1).
  ///
  /// In en, this message translates to:
  /// **'Show QR'**
  String get eventActionShowQr;

  /// No description provided for @eventActionQrWindow.
  ///
  /// In en, this message translates to:
  /// **'The QR code works from 1 hour before the start until 2 hours after the end.'**
  String get eventActionQrWindow;

  /// Semantic label of the Save icon (BRQ-03 S1.4).
  ///
  /// In en, this message translates to:
  /// **'Save event'**
  String get eventSaveAdd;

  /// Semantic label of the Save icon of a saved event.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get eventSaveRemove;

  /// Snackbar when saving failed and the icon went back.
  ///
  /// In en, this message translates to:
  /// **'Could not save the event. Try again.'**
  String get eventSaveFailedAdd;

  /// Snackbar when removing failed and the icon went back.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the event from saved. Try again.'**
  String get eventSaveFailedRemove;

  /// The pending save action in the sentence "Continue with <label>?" after sign-in (BRQ-03 A5, BRQ-01 AC4).
  ///
  /// In en, this message translates to:
  /// **'saving this event'**
  String get pendingSaveLabel;

  /// Row of the author's menu: copy the event into a new Draft (BRQ-04 S6).
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get eventActionDuplicate;

  /// No description provided for @eventPageMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventPageMenu;

  /// No description provided for @eventPageReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get eventPageReport;

  /// No description provided for @eventPageReportPhoto.
  ///
  /// In en, this message translates to:
  /// **'Report photo'**
  String get eventPageReportPhoto;

  /// App bar of a private link page (BRQ-07 S5).
  ///
  /// In en, this message translates to:
  /// **'Private event'**
  String get privateInviteTitle;

  /// Label of a Private Event.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privateInvitePrivate;

  /// Date and time of the event.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String privateInviteWhen(DateTime date, DateTime time);

  /// The Organizer name.
  ///
  /// In en, this message translates to:
  /// **'Organizer: {name}'**
  String privateInviteOrganizer(String name);

  /// Explains what the restricted view leaves out (BRQ-07 R6).
  ///
  /// In en, this message translates to:
  /// **'The place and the participants are shown after you join.'**
  String get privateInviteHidden;

  /// Opens the link and then the event page.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get privateInviteJoin;

  /// Link revoked, expired or used up (BRQ-07 A3).
  ///
  /// In en, this message translates to:
  /// **'Invitation no longer valid'**
  String get privateInviteInvalidTitle;

  /// Description of the invalid state.
  ///
  /// In en, this message translates to:
  /// **'Ask the organizer for a new link.'**
  String get privateInviteInvalidDescription;

  /// The event of the link was cancelled (BRQ-12 A11).
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get privateInviteCancelledTitle;

  /// Description of the cancelled state.
  ///
  /// In en, this message translates to:
  /// **'The organizer cancelled this event.'**
  String get privateInviteCancelledDescription;

  /// Name of the pending action in the prompt "Continue with ...?".
  ///
  /// In en, this message translates to:
  /// **'joining this private event'**
  String get pendingJoinPrivateLabel;

  /// Title of the organizer's participants screen (BRQ-05 S2, S4).
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get eventOrganizerTitle;

  /// Button of the event page that opens the organizer's participants screen.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get eventOrganizerButton;

  /// Empty state of the join request list (BRQ-05 A7).
  ///
  /// In en, this message translates to:
  /// **'No requests to decide'**
  String get eventRequestsEmpty;

  /// Approves a request.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get eventRequestsApprove;

  /// Declines a request.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get eventRequestsDecline;

  /// Snackbar after an approval.
  ///
  /// In en, this message translates to:
  /// **'{name} approved'**
  String eventRequestsApproved(String name);

  /// Snackbar after an approval of a full event (BRQ-05 A5).
  ///
  /// In en, this message translates to:
  /// **'{name} approved and put at the top of the waitlist'**
  String eventRequestsApprovedWaitlist(String name);

  /// Snackbar after a decline.
  ///
  /// In en, this message translates to:
  /// **'{name} declined'**
  String eventRequestsDeclined(String name);

  /// Refusal when the event started or was cancelled (BRQ-05 A7).
  ///
  /// In en, this message translates to:
  /// **'This event started or was cancelled, so requests can no longer be decided.'**
  String get eventRequestsClosed;

  /// Title when the list failed.
  ///
  /// In en, this message translates to:
  /// **'Requests did not load'**
  String get eventRequestsLoadError;

  /// Retry of the failed list.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventRequestsRetry;

  /// No description provided for @eventActionScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get eventActionScanQr;

  /// Invite action in the app bar of the event page (BRQ-07 S4).
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get eventInvite;

  /// Title of the invite screen.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get inviteTitle;

  /// Search field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get inviteSearchLabel;

  /// Search placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search by display name'**
  String get inviteSearchPlaceholder;

  /// Helper: no other identifier finds anyone (BRQ-07 R8).
  ///
  /// In en, this message translates to:
  /// **'Only the display name is searched.'**
  String get inviteSearchHelper;

  /// Empty search result.
  ///
  /// In en, this message translates to:
  /// **'Nobody found'**
  String get inviteNobodyFound;

  /// A candidate who is a member.
  ///
  /// In en, this message translates to:
  /// **'Already going'**
  String get inviteAlreadyGoing;

  /// A candidate already invited by the caller.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get inviteAlreadyInvited;

  /// Send button without a selection.
  ///
  /// In en, this message translates to:
  /// **'Send invitations'**
  String get inviteSend;

  /// Send button with a selection.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 invitation} other{Send {count} invitations}}'**
  String inviteSendCount(int count);

  /// Snackbar after sending.
  ///
  /// In en, this message translates to:
  /// **'Invitations sent'**
  String get inviteSent;

  /// Remaining daily invitations.
  ///
  /// In en, this message translates to:
  /// **'You can send {count} more today (up to {limit} a day).'**
  String inviteRemaining(int count, int limit);

  /// No invitations left.
  ///
  /// In en, this message translates to:
  /// **'You have sent all {limit} invitations for today. Try again tomorrow.'**
  String inviteNoneLeft(int limit);

  /// Shown when the selection would pass the daily limit (BRQ-07 A5).
  ///
  /// In en, this message translates to:
  /// **'Up to {limit} invitations a day.'**
  String inviteLimitReached(int limit);

  /// Title of the inviting restriction (BRQ-07 A6).
  ///
  /// In en, this message translates to:
  /// **'Inviting is paused'**
  String get inviteRestricted;

  /// End date of the restriction.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String inviteRestrictedUntil(DateTime date);

  /// Refusal INVITATION_COOLDOWN_ACTIVE.
  ///
  /// In en, this message translates to:
  /// **'Inviting is paused for now.'**
  String get inviteErrorCooldown;

  /// Refusal INVITATION_DAILY_LIMIT_REACHED.
  ///
  /// In en, this message translates to:
  /// **'The daily limit of invitations is reached.'**
  String get inviteErrorLimit;

  /// Counts of confirmed and unconfirmed participants.
  ///
  /// In en, this message translates to:
  /// **'{confirmed} confirmed · {unconfirmed} unconfirmed'**
  String eventRosterCounts(int confirmed, int unconfirmed);

  /// Empty roster.
  ///
  /// In en, this message translates to:
  /// **'Nobody has joined yet'**
  String get eventRosterEmpty;

  /// Caption of a confirmed participant.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get eventRosterConfirmedCaption;

  /// Caption of an unconfirmed participant.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get eventRosterUnconfirmedCaption;

  /// Title when the roster failed.
  ///
  /// In en, this message translates to:
  /// **'The list did not load'**
  String get eventRosterLoadError;

  /// Retry of a failed list.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventRosterRetry;

  /// Releases unconfirmed participants (BRQ-05 S4 step 3).
  ///
  /// In en, this message translates to:
  /// **'Release unconfirmed seats'**
  String get eventReleaseAction;

  /// Title of the release dialog.
  ///
  /// In en, this message translates to:
  /// **'Release unconfirmed seats?'**
  String get eventReleaseTitle;

  /// Description of the release dialog.
  ///
  /// In en, this message translates to:
  /// **'People who have not confirmed leave the event and the seats go to the waitlist in order. They are told that their seat was released.'**
  String get eventReleaseDescription;

  /// Confirms the release.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get eventReleaseConfirm;

  /// Closes the release dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep them'**
  String get eventReleaseCancel;

  /// Snackbar after a release.
  ///
  /// In en, this message translates to:
  /// **'{released, plural, =0{Nobody was released} =1{1 seat released} other{{released} seats released}}'**
  String eventReleaseDone(int released);

  /// Refusal before start minus 2 h (BRQ-05 R8).
  ///
  /// In en, this message translates to:
  /// **'Releasing opens 2 hours before the start.'**
  String get eventReleaseNotYet;

  /// Empty waitlist.
  ///
  /// In en, this message translates to:
  /// **'The waitlist is empty'**
  String get eventWaitlistEmpty;

  /// Promotes a waiting person into a free seat.
  ///
  /// In en, this message translates to:
  /// **'Move to participants'**
  String get eventWaitlistPromote;

  /// Title of the promotion dialog.
  ///
  /// In en, this message translates to:
  /// **'Move {name} to participants?'**
  String eventWaitlistPromoteTitle(String name);

  /// Description of the promotion dialog.
  ///
  /// In en, this message translates to:
  /// **'They get a seat out of turn and are told about it.'**
  String get eventWaitlistPromoteDescription;

  /// Snackbar after a promotion.
  ///
  /// In en, this message translates to:
  /// **'{name} is now going'**
  String eventWaitlistPromoted(String name);

  /// Refusal when the event is full (BRQ-05 R2).
  ///
  /// In en, this message translates to:
  /// **'There is no free seat to promote anyone.'**
  String get eventWaitlistFull;

  /// Refusal after the start.
  ///
  /// In en, this message translates to:
  /// **'The event started, so nobody can be promoted.'**
  String get eventWaitlistClosed;

  /// The sender of an invitation on the event page (BRQ-07 S4 step 2).
  ///
  /// In en, this message translates to:
  /// **'{name} invited you'**
  String invitationFrom(String name);

  /// Declines the invitation silently (R9).
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get invitationDecline;

  /// One-tap spam report (R10).
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get invitationReport;

  /// Snackbar with the case number (AC12).
  ///
  /// In en, this message translates to:
  /// **'Report sent. Case {number}'**
  String invitationReported(String number);

  /// Snackbar action after a spam report: opens the block flow for the sender (BRQ-07 S4 step 4).
  ///
  /// In en, this message translates to:
  /// **'Block sender'**
  String get invitationBlockSender;

  /// Refusal INVITATION_NOT_ACTIVE or INVITATION_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer active.'**
  String get invitationGone;

  /// The Chat entry with the unread count, capped at 99+ (BRQ-09 AC11).
  ///
  /// In en, this message translates to:
  /// **'Chat · {count}'**
  String eventPageChatEntryUnread(String count);

  /// Event page button that opens the OS calendar dialog (BRQ-08 S3).
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get eventCalendarAdd;

  /// Snackbar after the calendar entry was saved.
  ///
  /// In en, this message translates to:
  /// **'Added to your calendar'**
  String get eventCalendarAdded;

  /// Snackbar when nothing was saved: the dialog was closed or calendar access is denied (BRQ-08 A8).
  ///
  /// In en, this message translates to:
  /// **'Not added to the calendar. If Kezin has no calendar access, allow it in your phone settings.'**
  String get eventCalendarNotAdded;

  /// No description provided for @eventActionCheckOff.
  ///
  /// In en, this message translates to:
  /// **'Who was there'**
  String get eventActionCheckOff;

  /// No description provided for @eventAttendanceMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked {marked} of {total}'**
  String eventAttendanceMarked(int marked, int total);

  /// No description provided for @eventAttendanceCame.
  ///
  /// In en, this message translates to:
  /// **'{came} of {total} came'**
  String eventAttendanceCame(int came, int total);

  /// No description provided for @eventAttendanceNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Attendance not recorded'**
  String get eventAttendanceNotRecorded;

  /// Event editor (BRQ-04): Cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get eventEditorCancel;

  /// Event editor (BRQ-04): Done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get eventEditorDone;

  /// Event editor (BRQ-04): Add
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get eventEditorAdd;

  /// Event editor (BRQ-04): Change
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get eventEditorChange;

  /// Event editor (BRQ-04): Edit:…
  ///
  /// In en, this message translates to:
  /// **'Edit: {block}'**
  String eventEditorEditBlock(String block);

  /// Event editor (BRQ-04): Add:…
  ///
  /// In en, this message translates to:
  /// **'Add: {block}'**
  String eventEditorAddBlock(String block);

  /// Event editor (BRQ-04): Left to fill in:…
  ///
  /// In en, this message translates to:
  /// **'Left to fill in: {count}'**
  String eventEditorRemaining(int count);

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} error on the page} other{{count} errors on the page}}'**
  String eventEditorErrorsTitle(int count);

  /// Event editor (BRQ-04): Fix the blocks below. The draft is saved.
  ///
  /// In en, this message translates to:
  /// **'Fix the blocks below. The draft is saved.'**
  String get eventEditorErrorsMessage;

  /// Event editor (BRQ-04): Continue the draft?
  ///
  /// In en, this message translates to:
  /// **'Continue the draft?'**
  String get eventEditorDraftOfferTitle;

  /// Event editor (BRQ-04): “…
  ///
  /// In en, this message translates to:
  /// **'“{title}” · saved {savedAt}. You can continue it or start a new event.'**
  String eventEditorDraftOfferSummary(String title, String savedAt);

  /// Event editor (BRQ-04): You can continue it or start a new event.
  ///
  /// In en, this message translates to:
  /// **'You can continue it or start a new event.'**
  String get eventEditorDraftOfferHint;

  /// Event editor (BRQ-04): Draft restored
  ///
  /// In en, this message translates to:
  /// **'Draft restored'**
  String get eventEditorDraftRestored;

  /// Event editor (BRQ-04): Start over
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get eventEditorStartOver;

  /// Event editor (BRQ-04): Delete the draft?
  ///
  /// In en, this message translates to:
  /// **'Delete the draft?'**
  String get eventEditorDeleteDraftTitle;

  /// Event editor (BRQ-04): The draft and its photos will be deleted and cannot be restored. Published event…
  ///
  /// In en, this message translates to:
  /// **'The draft and its photos will be deleted and cannot be restored. Published events are not affected.'**
  String get eventEditorDeleteDraftDescription;

  /// Event editor (BRQ-04): Delete draft
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get eventEditorDeleteDraftConfirm;

  /// Event editor (BRQ-04): No network
  ///
  /// In en, this message translates to:
  /// **'No network'**
  String get eventEditorOfflineTitle;

  /// Event editor (BRQ-04): The draft is kept on this device and will be sent when the internet is back. Pub…
  ///
  /// In en, this message translates to:
  /// **'The draft is kept on this device and will be sent when the internet is back. Publishing is not available yet.'**
  String get eventEditorOfflineMessage;

  /// Event editor (BRQ-04): Could not publish. The draft is saved
  ///
  /// In en, this message translates to:
  /// **'Could not publish. The draft is saved'**
  String get eventEditorPublishFailed;

  /// Event editor (BRQ-04): Could not save the changes
  ///
  /// In en, this message translates to:
  /// **'Could not save the changes'**
  String get eventEditorSaveFailed;

  /// Event editor (BRQ-04): Open the rule
  ///
  /// In en, this message translates to:
  /// **'Open the rule'**
  String get eventEditorProhibitedOpenRule;

  /// Event editor (BRQ-04): This event will be reviewed
  ///
  /// In en, this message translates to:
  /// **'This event will be reviewed'**
  String get eventEditorReviewTitle;

  /// Event editor (BRQ-04): Events for two and events with a gender restriction are always reviewed by a mod…
  ///
  /// In en, this message translates to:
  /// **'Events for two and events with a gender restriction are always reviewed by a moderator before publication, usually within 2 hours.'**
  String get eventEditorReviewMessage;

  /// Event editor (BRQ-04): Everything is copied except the dates
  ///
  /// In en, this message translates to:
  /// **'Everything is copied except the dates'**
  String get eventEditorDuplicatedTitle;

  /// Event editor (BRQ-04): Participants, the chat and records are not copied. Set a new date and time.
  ///
  /// In en, this message translates to:
  /// **'Participants, the chat and records are not copied. Set a new date and time.'**
  String get eventEditorDuplicatedMessage;

  /// Event editor (BRQ-04): Event published
  ///
  /// In en, this message translates to:
  /// **'Event published'**
  String get eventEditorPublishedTitle;

  /// Event editor (BRQ-04): A private event is visible by link. Share it with the people you want to invite.
  ///
  /// In en, this message translates to:
  /// **'A private event is visible by link. Share it with the people you want to invite.'**
  String get eventEditorPublishedPrivate;

  /// Event editor (BRQ-04): The event is visible in the feed and in search.
  ///
  /// In en, this message translates to:
  /// **'The event is visible in the feed and in search.'**
  String get eventEditorPublishedPublic;

  /// Event editor (BRQ-04): Open the event
  ///
  /// In en, this message translates to:
  /// **'Open the event'**
  String get eventEditorOpenEvent;

  /// Event editor (BRQ-04): Share
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get eventEditorShare;

  /// Event editor (BRQ-04): Sent for review
  ///
  /// In en, this message translates to:
  /// **'Sent for review'**
  String get eventEditorUnderReviewTitle;

  /// Event editor (BRQ-04): A decision usually takes up to 2 hours (09:00–23:00), 24 hours at most. We will …
  ///
  /// In en, this message translates to:
  /// **'A decision usually takes up to 2 hours (09:00–23:00), 24 hours at most. We will notify you when the event appears in the feed.'**
  String get eventEditorUnderReviewMessage;

  /// Event editor (BRQ-04): To the event
  ///
  /// In en, this message translates to:
  /// **'To the event'**
  String get eventEditorToEvent;

  /// Event editor (BRQ-04): To the home page
  ///
  /// In en, this message translates to:
  /// **'To the home page'**
  String get eventEditorToHome;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Saved. {count} person notified} other{Saved. {count} people notified}}'**
  String eventEditorSavedNotified(int count);

  /// Event editor (BRQ-04): Less than 2 hours to the start
  ///
  /// In en, this message translates to:
  /// **'Less than 2 hours to the start'**
  String get eventEditLateTitle;

  /// Event editor (BRQ-04): Participants have already confirmed. If half of them leave after the change, the…
  ///
  /// In en, this message translates to:
  /// **'Participants have already confirmed. If half of them leave after the change, the edit counts as a cancellation of the event.'**
  String get eventEditLateDescription;

  /// Event editor (BRQ-04): Save anyway
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get eventEditLateConfirm;

  /// Event editor (BRQ-04): The capacity cannot be reduced
  ///
  /// In en, this message translates to:
  /// **'The capacity cannot be reduced'**
  String get eventEditCapacityTitle;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} person has joined. Enter {count} or more.} other{{count} people have joined. Enter {count} or more.}}'**
  String eventEditCapacityMessage(int count);

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} person has joined: not less than {count}} other{{count} people have joined: not less than {count}}}'**
  String eventEditorErrorCapacityJoined(int count);

  /// Event editor (BRQ-04): Restriction
  ///
  /// In en, this message translates to:
  /// **'Restriction'**
  String get eventEditRestrictionLockedLabel;

  /// Event editor (BRQ-04): No restrictions
  ///
  /// In en, this message translates to:
  /// **'No restrictions'**
  String get eventEditRestrictionLockedValue;

  /// Event editor (BRQ-04): It cannot be added after people joined. Cancel the event and create a new one.
  ///
  /// In en, this message translates to:
  /// **'It cannot be added after people joined. Cancel the event and create a new one.'**
  String get eventEditRestrictionLockedHelper;

  /// Event editor (BRQ-04): Event title
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get eventEditorTitlePlaceholder;

  /// Event editor (BRQ-04): No category chosen
  ///
  /// In en, this message translates to:
  /// **'No category chosen'**
  String get eventEditorCategoryMissing;

  /// Event editor (BRQ-04): No type chosen
  ///
  /// In en, this message translates to:
  /// **'No type chosen'**
  String get eventEditorTypeMissing;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{min, plural, one{At least {min} character} other{At least {min} characters}}'**
  String eventEditorErrorMin(int min);

  /// Event editor (BRQ-04): Choose a category
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get eventEditorErrorCategory;

  /// Event editor (BRQ-04): Choose the type
  ///
  /// In en, this message translates to:
  /// **'Choose the type'**
  String get eventEditorErrorType;

  /// Event editor (BRQ-04): The event type cannot be changed after publication
  ///
  /// In en, this message translates to:
  /// **'The event type cannot be changed after publication'**
  String get eventEditorTypeLocked;

  /// Event editor (BRQ-04): When we meet
  ///
  /// In en, this message translates to:
  /// **'When we meet'**
  String get eventEditorWhenPlaceholder;

  /// Event editor (BRQ-04): Where we meet
  ///
  /// In en, this message translates to:
  /// **'Where we meet'**
  String get eventEditorWherePlaceholder;

  /// Event editor (BRQ-04): How many people and how to join
  ///
  /// In en, this message translates to:
  /// **'How many people and how to join'**
  String get eventEditorPeoplePlaceholder;

  /// Event editor (BRQ-04): Restriction, level, equipment
  ///
  /// In en, this message translates to:
  /// **'Restriction, level, equipment'**
  String get eventEditorExtrasPlaceholder;

  /// Event editor (BRQ-04): Set the date and time
  ///
  /// In en, this message translates to:
  /// **'Set the date and time'**
  String get eventEditorErrorWhen;

  /// Event editor (BRQ-04): Choose a place or enter an address
  ///
  /// In en, this message translates to:
  /// **'Choose a place or enter an address'**
  String get eventEditorErrorWhere;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String eventEditorWhenValue(String date, String time);

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Up to {count} person} other{Up to {count} people}} · {policy}'**
  String eventEditorPeopleValue(int count, String policy);

  /// Event editor (BRQ-04): open joining
  ///
  /// In en, this message translates to:
  /// **'open joining'**
  String get eventEditorPolicyOpenShort;

  /// Event editor (BRQ-04): joining by request
  ///
  /// In en, this message translates to:
  /// **'joining by request'**
  String get eventEditorPolicyApprovalShort;

  /// Event editor (BRQ-04): Equipment:…
  ///
  /// In en, this message translates to:
  /// **'Equipment: {equipment}'**
  String eventEditorExtrasEquipment(String equipment);

  /// Event editor (BRQ-04): Restriction:…
  ///
  /// In en, this message translates to:
  /// **'Restriction: {restriction}'**
  String eventEditorExtrasRestriction(String restriction);

  /// Event editor (BRQ-04): Costs outside Kezin:…
  ///
  /// In en, this message translates to:
  /// **'Costs outside Kezin: {amount} ₸'**
  String eventEditorExtrasCost(int amount);

  /// Event editor (BRQ-04): Tell what you will do and who the event suits
  ///
  /// In en, this message translates to:
  /// **'Tell what you will do and who the event suits'**
  String get eventEditorAboutPlaceholder;

  /// Event editor (BRQ-04): Optional · up to 5 photos
  ///
  /// In en, this message translates to:
  /// **'Optional · up to 5 photos'**
  String get eventEditorPhotosOptional;

  /// Event editor (BRQ-04): Add photos of the event
  ///
  /// In en, this message translates to:
  /// **'Add photos of the event'**
  String get eventEditorPhotosPrompt;

  /// Event editor (BRQ-04): Choose photos
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get eventEditorPhotosChoose;

  /// Event editor (BRQ-04): Up to 5 photos · JPEG, PNG, HEIC · up to 10 MB
  ///
  /// In en, this message translates to:
  /// **'Up to 5 photos · JPEG, PNG, HEIC · up to 10 MB'**
  String get eventEditorPhotosRequirements;

  /// Event editor (BRQ-04): Title and type
  ///
  /// In en, this message translates to:
  /// **'Title and type'**
  String get eventEditorSheetHeaderTitle;

  /// Event editor (BRQ-04): Event type
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get eventEditorTypeLabel;

  /// Event editor (BRQ-04): Choose the event type
  ///
  /// In en, this message translates to:
  /// **'Choose the event type'**
  String get eventEditorErrorTypeSheet;

  /// Event editor (BRQ-04): Cannot be changed after publication
  ///
  /// In en, this message translates to:
  /// **'Cannot be changed after publication'**
  String get eventEditorTypeLockedSheet;

  /// Event editor (BRQ-04): More
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventEditorCategoryMore;

  /// Event editor (BRQ-04): Start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get eventEditorStart;

  /// Event editor (BRQ-04): End
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get eventEditorEnd;

  /// Event editor (BRQ-04): Date
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventEditorDateLabel;

  /// Event editor (BRQ-04): Time
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get eventEditorTimeLabel;

  /// Event editor (BRQ-04): DD.MM
  ///
  /// In en, this message translates to:
  /// **'DD.MM'**
  String get eventEditorDatePlaceholder;

  /// Event editor (BRQ-04): HH:MM
  ///
  /// In en, this message translates to:
  /// **'HH:MM'**
  String get eventEditorTimePlaceholder;

  /// Event editor (BRQ-04): For example, 14.12
  ///
  /// In en, this message translates to:
  /// **'For example, 14.12'**
  String get eventEditorDateExample;

  /// Event editor (BRQ-04): Filled in after the start
  ///
  /// In en, this message translates to:
  /// **'Filled in after the start'**
  String get eventEditorEndAfterStart;

  /// Event editor (BRQ-04): The same day
  ///
  /// In en, this message translates to:
  /// **'The same day'**
  String get eventEditorSameDay;

  /// Event editor (BRQ-04): Today,…
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String eventEditorToday(String date);

  /// Event editor (BRQ-04): Almaty time · type the date and time or choose them with the icon
  ///
  /// In en, this message translates to:
  /// **'Almaty time · type the date and time or choose them with the icon'**
  String get eventEditorWhenCaption;

  /// Event editor (BRQ-04): The event starts in less than an hour
  ///
  /// In en, this message translates to:
  /// **'The event starts in less than an hour'**
  String get eventEditorSoonTitle;

  /// Event editor (BRQ-04): Participants will not get the 24-hour reminder. You can still publish.
  ///
  /// In en, this message translates to:
  /// **'Participants will not get the 24-hour reminder. You can still publish.'**
  String get eventEditorSoonMessage;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{place} is open {hours} {weekday, select, mon{on Monday} tue{on Tuesday} wed{on Wednesday} thu{on Thursday} fri{on Friday} sat{on Saturday} other{on Sunday}}, the event is at {time}. You can publish if you have an agreement with the venue.'**
  String eventEditorPlaceClosedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  );

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{place} is closed {weekday, select, mon{on Monday} tue{on Tuesday} wed{on Wednesday} thu{on Thursday} fri{on Friday} sat{on Saturday} other{on Sunday}}. You can publish if you have an agreement with the venue.'**
  String eventEditorPlaceClosedDayMessage(String place, String weekday);

  /// Event editor (BRQ-04): The hours of the place have changed
  ///
  /// In en, this message translates to:
  /// **'The hours of the place have changed'**
  String get eventEditorHoursChangedTitle;

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{place} is now open {hours} {weekday, select, mon{on Monday} tue{on Tuesday} wed{on Wednesday} thu{on Thursday} fri{on Friday} sat{on Saturday} other{on Sunday}}, your event is at {time}. The address is kept: change the time or the place.'**
  String eventEditorHoursChangedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  );

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{place} is now closed {weekday, select, mon{on Monday} tue{on Tuesday} wed{on Wednesday} thu{on Thursday} fri{on Friday} sat{on Saturday} other{on Sunday}}. The address is kept: change the time or the place.'**
  String eventEditorHoursChangedDayMessage(String place, String weekday);

  /// Event editor (BRQ-04): Choose a date
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get eventEditorDatePickerTitle;

  /// Event editor (BRQ-04): Choose the date
  ///
  /// In en, this message translates to:
  /// **'Choose the date'**
  String get eventEditorDatePickerConfirm;

  /// Event editor (BRQ-04): Not available for events for two
  ///
  /// In en, this message translates to:
  /// **'Not available for events for two'**
  String get eventEditorJoinOpenUnavailable;

  /// Event editor (BRQ-04): Joining by request only
  ///
  /// In en, this message translates to:
  /// **'Joining by request only'**
  String get eventEditorJoinAdjustedTitle;

  /// Event editor (BRQ-04): We filled in the app language. You can change it
  ///
  /// In en, this message translates to:
  /// **'We filled in the app language. You can change it'**
  String get eventEditorLanguagesHelper;

  /// Event editor (BRQ-04): Choose at least one language
  ///
  /// In en, this message translates to:
  /// **'Choose at least one language'**
  String get eventEditorErrorLanguages;

  /// Event editor (BRQ-04): Popular places of Almaty or any address
  ///
  /// In en, this message translates to:
  /// **'Popular places of Almaty or any address'**
  String get eventEditorWhereHint;

  /// Event editor (BRQ-04): Choose from popular places
  ///
  /// In en, this message translates to:
  /// **'Choose from popular places'**
  String get eventEditorWherePopular;

  /// Event editor (BRQ-04): Enter an address
  ///
  /// In en, this message translates to:
  /// **'Enter an address'**
  String get eventEditorWhereAddress;

  /// Event editor (BRQ-04): Change the place
  ///
  /// In en, this message translates to:
  /// **'Change the place'**
  String get eventEditorWhereChange;

  /// Event editor (BRQ-04): For example, the car park at Medeu
  ///
  /// In en, this message translates to:
  /// **'For example, the car park at Medeu'**
  String get eventEditorMeetingPointPlaceholder;

  /// Event editor (BRQ-04): Optional. Where we gather before the start
  ///
  /// In en, this message translates to:
  /// **'Optional. Where we gather before the start'**
  String get eventEditorMeetingPointHelper;

  /// Event editor (BRQ-04): For example: a group by a stream on the trail
  ///
  /// In en, this message translates to:
  /// **'For example: a group by a stream on the trail'**
  String get eventEditorPhotosAltPlaceholder;

  /// Event editor (BRQ-04): Photo…
  ///
  /// In en, this message translates to:
  /// **'Photo {index}'**
  String eventEditorPhotoName(int index);

  /// Event editor (BRQ-04): text with parameters, see the message.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String eventEditorPhotoSize(String size);

  /// Event editor (BRQ-04): Uploading…
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get eventEditorPhotoUploadingStatus;

  /// Event editor (BRQ-04): Could not upload: try again
  ///
  /// In en, this message translates to:
  /// **'Could not upload: try again'**
  String get eventEditorPhotoFailedStatus;

  /// Event editor (BRQ-04): Could not upload the attachment
  ///
  /// In en, this message translates to:
  /// **'Could not upload the attachment'**
  String get eventEditorPhotoFailedMessage;

  /// Event editor (BRQ-04): Event photos
  ///
  /// In en, this message translates to:
  /// **'Event photos'**
  String get eventEditorPhotoMenuTitle;

  /// Event editor (BRQ-04): Take a photo
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get eventEditorPhotoTake;

  /// Event editor (BRQ-04): Choose from the gallery
  ///
  /// In en, this message translates to:
  /// **'Choose from the gallery'**
  String get eventEditorPhotoGallery;

  /// Event editor (BRQ-04): Delete photo
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get eventEditorPhotoDelete;

  /// Event editor (BRQ-04): Allow Kezin to use the camera?
  ///
  /// In en, this message translates to:
  /// **'Allow Kezin to use the camera?'**
  String get eventEditorCameraAccessTitle;

  /// Event editor (BRQ-04): The camera is needed to take a photo of the place of the event.
  ///
  /// In en, this message translates to:
  /// **'The camera is needed to take a photo of the place of the event.'**
  String get eventEditorCameraAccessMessage;

  /// Event editor (BRQ-04): Allow Kezin to access photos?
  ///
  /// In en, this message translates to:
  /// **'Allow Kezin to access photos?'**
  String get eventEditorPhotosAccessTitle;

  /// Event editor (BRQ-04): Photos are needed to add them to the event. Kezin sees only the photos you choos…
  ///
  /// In en, this message translates to:
  /// **'Photos are needed to add them to the event. Kezin sees only the photos you choose.'**
  String get eventEditorPhotosAccessMessage;

  /// Event editor (BRQ-04): Allow
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get eventEditorAllow;

  /// Event editor (BRQ-04): Not now
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get eventEditorNotNow;

  /// Event editor (BRQ-04): No access to the camera
  ///
  /// In en, this message translates to:
  /// **'No access to the camera'**
  String get eventEditorCameraDenied;

  /// Event editor (BRQ-04): No access to photos
  ///
  /// In en, this message translates to:
  /// **'No access to photos'**
  String get eventEditorPhotosDenied;

  /// Event editor (BRQ-04): Allow access in the device settings. The draft is saved.
  ///
  /// In en, this message translates to:
  /// **'Allow access in the device settings. The draft is saved.'**
  String get eventEditorAccessDeniedMessage;

  /// Event editor (BRQ-04): Open settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get eventEditorOpenSettings;

  /// Event editor (BRQ-04): Who can join
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get eventEditorRestrictionWho;

  /// Event editor (BRQ-04): Women only
  ///
  /// In en, this message translates to:
  /// **'Women only'**
  String get eventEditorRestrictionWomen;

  /// Event editor (BRQ-04): Men only
  ///
  /// In en, this message translates to:
  /// **'Men only'**
  String get eventEditorRestrictionMen;

  /// Event editor (BRQ-04): By age
  ///
  /// In en, this message translates to:
  /// **'By age'**
  String get eventEditorRestrictionAge;

  /// Event editor (BRQ-04): From…
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max} years old'**
  String eventEditorRestrictionAgeRange(int min, int max);

  /// Event editor (BRQ-04): From…
  ///
  /// In en, this message translates to:
  /// **'From {min} years old'**
  String eventEditorRestrictionAgeFrom(int min);

  /// Event editor (BRQ-04): What to bring
  ///
  /// In en, this message translates to:
  /// **'What to bring'**
  String get eventEditorEquipmentHelper;

  /// Event editor (BRQ-04): Costs outside Kezin
  ///
  /// In en, this message translates to:
  /// **'Costs outside Kezin'**
  String get eventEditorCostCheckbox;

  /// Event editor (BRQ-04): For example, tickets or rent. Kezin charges nothing
  ///
  /// In en, this message translates to:
  /// **'For example, tickets or rent. Kezin charges nothing'**
  String get eventEditorCostDescription;

  /// Event editor (BRQ-04): Amount, ₸
  ///
  /// In en, this message translates to:
  /// **'Amount, ₸'**
  String get eventEditorCostAmountLabel;

  /// Event editor (BRQ-04): Per person
  ///
  /// In en, this message translates to:
  /// **'Per person'**
  String get eventEditorCostAmountHelper;

  /// Event editor (BRQ-04): Enter the amount
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get eventEditorErrorCostAmount;

  /// Event editor (BRQ-04): What it covers
  ///
  /// In en, this message translates to:
  /// **'What it covers'**
  String get eventEditorCostCoversLabel;

  /// Event editor (BRQ-04): For example: park entry and transfer
  ///
  /// In en, this message translates to:
  /// **'For example: park entry and transfer'**
  String get eventEditorCostCoversPlaceholder;

  /// Event editor (BRQ-04): Say what the amount includes
  ///
  /// In en, this message translates to:
  /// **'Say what the amount includes'**
  String get eventEditorErrorCostCovers;

  /// Event editor (BRQ-04): How it is paid
  ///
  /// In en, this message translates to:
  /// **'How it is paid'**
  String get eventEditorCostHowPaidLabel;

  /// Event editor (BRQ-04): To the organizer on site
  ///
  /// In en, this message translates to:
  /// **'To the organizer on site'**
  String get eventEditorCostHowPaidOnSite;

  /// Event editor (BRQ-04): By transfer to the organizer
  ///
  /// In en, this message translates to:
  /// **'By transfer to the organizer'**
  String get eventEditorCostHowPaidTransfer;

  /// Event editor (BRQ-04): On site, everyone for themselves
  ///
  /// In en, this message translates to:
  /// **'On site, everyone for themselves'**
  String get eventEditorCostHowPaidVenue;

  /// Event editor (BRQ-04): The costs are shown on the event card. Payment happens outside Kezin.
  ///
  /// In en, this message translates to:
  /// **'The costs are shown on the event card. Payment happens outside Kezin.'**
  String get eventEditorCostNotice;

  /// Event editor (BRQ-04): Rule P19 of the Community Rules: events with a sexual purpose and dating events …
  ///
  /// In en, this message translates to:
  /// **'Rule P19 of the Community Rules: events with a sexual purpose and dating events are prohibited. The title and description of an event must not invite to them.'**
  String get eventEditorRuleText;

  /// Event editor (BRQ-04): Got it
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get eventEditorRuleClose;

  /// Event editor (BRQ-04): Category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get eventEditorCategoriesTitle;

  /// Name of the create-event pending action in the sentence "Continue with <action>?" (BRQ-01 A27).
  ///
  /// In en, this message translates to:
  /// **'creating an event'**
  String get pendingActionCreateEvent;

  /// No description provided for @eventActionEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Title, time, place and description'**
  String get eventActionEditDescription;

  /// No description provided for @eventActionDuplicateDescription.
  ///
  /// In en, this message translates to:
  /// **'A new event with the same details'**
  String get eventActionDuplicateDescription;

  /// No description provided for @eventActionInviteLinkDescription.
  ///
  /// In en, this message translates to:
  /// **'Create, copy or revoke it'**
  String get eventActionInviteLinkDescription;

  /// No description provided for @eventCancelActionDescription.
  ///
  /// In en, this message translates to:
  /// **'Participants get a notification'**
  String get eventCancelActionDescription;

  /// No description provided for @eventRequestsTab.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get eventRequestsTab;

  /// No description provided for @eventRosterTab.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get eventRosterTab;

  /// No description provided for @eventWaitlistTab.
  ///
  /// In en, this message translates to:
  /// **'Waitlist'**
  String get eventWaitlistTab;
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
