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

  /// Title of the event form app bar.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventEditorTitle;

  /// Close button of the event form; the Draft is kept.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get eventEditorClose;

  /// Title of the loading state of the event form.
  ///
  /// In en, this message translates to:
  /// **'Opening the form'**
  String get eventEditorLoadingTitle;

  /// Title when a device Draft exists (BRQ-04 S1.1, AC22).
  ///
  /// In en, this message translates to:
  /// **'You have an unfinished event'**
  String get eventEditorChoiceTitle;

  /// Description of the Draft choice.
  ///
  /// In en, this message translates to:
  /// **'Continue where you stopped or start a new one.'**
  String get eventEditorChoiceDescription;

  /// Continue the kept Draft.
  ///
  /// In en, this message translates to:
  /// **'Continue draft'**
  String get eventEditorContinueDraft;

  /// Start a new event and drop the kept Draft.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventEditorNewEvent;

  /// Label of the Public / Private choice.
  ///
  /// In en, this message translates to:
  /// **'Who can see the event'**
  String get eventEditorVisibilityLabel;

  /// Public event option.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get eventEditorVisibilityPublic;

  /// Private event option.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get eventEditorVisibilityPrivate;

  /// Label of the title field.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventEditorTitleLabel;

  /// Label of the description field.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventEditorDescriptionLabel;

  /// Label of the category field.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get eventEditorCategoryLabel;

  /// Placeholder of the category field.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get eventEditorCategoryPlaceholder;

  /// Shown when the category list is empty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get eventEditorCategoriesEmpty;

  /// Helper when the category catalog failed.
  ///
  /// In en, this message translates to:
  /// **'Categories did not load. Your input is kept.'**
  String get eventEditorCategoriesFailed;

  /// Label of the start date field.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get eventEditorStartDate;

  /// Label of the start time field.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get eventEditorStartTime;

  /// Label of the end date field.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get eventEditorEndDate;

  /// Label of the end time field.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get eventEditorEndTime;

  /// Time zone note of the time pickers.
  ///
  /// In en, this message translates to:
  /// **'Almaty time'**
  String get eventEditorTimezone;

  /// Confirm button of the date picker.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get eventEditorPickerConfirm;

  /// Done button of the time and multi-select pickers.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get eventEditorPickerDone;

  /// Label of the capacity field.
  ///
  /// In en, this message translates to:
  /// **'Number of people'**
  String get eventEditorCapacityLabel;

  /// Helper of the capacity field.
  ///
  /// In en, this message translates to:
  /// **'Including you, at least 2'**
  String get eventEditorCapacityHelper;

  /// Label of the Join Policy choice.
  ///
  /// In en, this message translates to:
  /// **'How people join'**
  String get eventEditorJoinPolicyLabel;

  /// Open Join Policy.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get eventEditorJoinOpen;

  /// Approval Join Policy.
  ///
  /// In en, this message translates to:
  /// **'By approval'**
  String get eventEditorJoinApproval;

  /// What the Open option means.
  ///
  /// In en, this message translates to:
  /// **'People join right away while there are seats.'**
  String get eventEditorJoinOpenDescription;

  /// What the By approval option means.
  ///
  /// In en, this message translates to:
  /// **'You confirm each participant.'**
  String get eventEditorJoinApprovalDescription;

  /// Heading of the date and time fields.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get eventEditorSectionWhen;

  /// Heading of the place fields.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get eventEditorSectionWhere;

  /// Heading of the capacity, join and restriction fields.
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get eventEditorSectionWho;

  /// Heading of the optional fields.
  ///
  /// In en, this message translates to:
  /// **'Additional'**
  String get eventEditorSectionExtra;

  /// Explains rule A5 (BRQ-04 A5, AC3).
  ///
  /// In en, this message translates to:
  /// **'A public event for 2 people needs your approval for each request, so it was switched to By approval.'**
  String get eventEditorJoinAdjusted;

  /// Label of the event languages field.
  ///
  /// In en, this message translates to:
  /// **'Event languages'**
  String get eventEditorLanguagesLabel;

  /// Add chip of the languages field.
  ///
  /// In en, this message translates to:
  /// **'Add language'**
  String get eventEditorLanguagesAdd;

  /// Placeholder of the languages field.
  ///
  /// In en, this message translates to:
  /// **'Choose languages'**
  String get eventEditorLanguagesPlaceholder;

  /// Russian language option.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get eventEditorLanguageRu;

  /// Kazakh language option.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get eventEditorLanguageKk;

  /// English language option.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get eventEditorLanguageEn;

  /// Other language option.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventEditorLanguageOther;

  /// Checkbox that reveals the restriction fields.
  ///
  /// In en, this message translates to:
  /// **'Add a restriction'**
  String get eventEditorRestrictionCheckbox;

  /// Description of the restriction checkbox.
  ///
  /// In en, this message translates to:
  /// **'By age or gender, always with a reason.'**
  String get eventEditorRestrictionDescription;

  /// Label of the minimum age field.
  ///
  /// In en, this message translates to:
  /// **'Minimum age'**
  String get eventEditorAgeMinLabel;

  /// Label of the maximum age field.
  ///
  /// In en, this message translates to:
  /// **'Maximum age (optional)'**
  String get eventEditorAgeMaxLabel;

  /// Label of the gender field.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get eventEditorGenderLabel;

  /// Placeholder of the gender field.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get eventEditorGenderPlaceholder;

  /// Female gender option.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get eventEditorGenderFemale;

  /// Male gender option.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get eventEditorGenderMale;

  /// Label of the justification field.
  ///
  /// In en, this message translates to:
  /// **'Reason for the restriction'**
  String get eventEditorJustificationLabel;

  /// Placeholder of the justification field.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason'**
  String get eventEditorJustificationPlaceholder;

  /// Justification: comfort and trust (BRQ-04 R5).
  ///
  /// In en, this message translates to:
  /// **'Comfort and trust in the group'**
  String get eventEditorJustificationComfort;

  /// Justification: age-appropriate activity.
  ///
  /// In en, this message translates to:
  /// **'Age-appropriate activity'**
  String get eventEditorJustificationAge;

  /// Justification: venue or legal requirement.
  ///
  /// In en, this message translates to:
  /// **'Venue or legal requirement'**
  String get eventEditorJustificationVenue;

  /// Label of the skill level field.
  ///
  /// In en, this message translates to:
  /// **'Skill level'**
  String get eventEditorSkillLabel;

  /// Placeholder of the skill level field.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get eventEditorSkillPlaceholder;

  /// Any skill level.
  ///
  /// In en, this message translates to:
  /// **'Any level'**
  String get eventEditorSkillAny;

  /// Beginner skill level.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get eventEditorSkillBeginner;

  /// Intermediate skill level.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get eventEditorSkillIntermediate;

  /// Advanced skill level.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get eventEditorSkillAdvanced;

  /// Label of the equipment field.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get eventEditorEquipmentLabel;

  /// Placeholder of the equipment field.
  ///
  /// In en, this message translates to:
  /// **'For example, sneakers and water'**
  String get eventEditorEquipmentPlaceholder;

  /// Error of an empty required field.
  ///
  /// In en, this message translates to:
  /// **'Fill in this field'**
  String get eventEditorErrorRequired;

  /// Error of the missing visibility.
  ///
  /// In en, this message translates to:
  /// **'Choose Public or Private'**
  String get eventEditorErrorVisibility;

  /// Error of a text that is too short or too long.
  ///
  /// In en, this message translates to:
  /// **'Use {min} to {max} characters'**
  String eventEditorErrorLength(int min, int max);

  /// Error of a start in the past (BRQ-04 R2).
  ///
  /// In en, this message translates to:
  /// **'The start must be in the future'**
  String get eventEditorErrorStartInPast;

  /// Error on the end time (BRQ-04 AC2).
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start'**
  String get eventEditorErrorEndBeforeStart;

  /// Error of a capacity below 2 (BRQ-04 R4).
  ///
  /// In en, this message translates to:
  /// **'At least 2 people: you and one more'**
  String get eventEditorErrorCapacity;

  /// Error of an age below 18 (BRQ-04 R5).
  ///
  /// In en, this message translates to:
  /// **'The minimum is 18'**
  String get eventEditorErrorAgeBelowAdult;

  /// Error of an inverted age range.
  ///
  /// In en, this message translates to:
  /// **'The maximum must not be below the minimum'**
  String get eventEditorErrorAgeRange;

  /// Error of a restriction without justification (BRQ-04 AC4).
  ///
  /// In en, this message translates to:
  /// **'Choose a reason for the restriction'**
  String get eventEditorErrorJustification;

  /// Error of a restriction without any criterion.
  ///
  /// In en, this message translates to:
  /// **'Set an age or a gender, or remove the restriction'**
  String get eventEditorErrorRestrictionEmpty;

  /// Title of the place picker (BRQ-04 S7).
  ///
  /// In en, this message translates to:
  /// **'Event location'**
  String get eventPlaceTitle;

  /// Tab with the catalog of places.
  ///
  /// In en, this message translates to:
  /// **'Popular places'**
  String get eventPlaceTabPlaces;

  /// Tab and action to enter an address (BRQ-04 S7.5).
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get eventPlaceTabAddress;

  /// Label of the place search field.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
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

  /// Heading of the description.
  ///
  /// In en, this message translates to:
  /// **'About the place'**
  String get eventPlaceAbout;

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

  /// Warning of BRQ-04 A19; saving is still allowed.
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

  /// Label of the Event Location field.
  ///
  /// In en, this message translates to:
  /// **'Event location'**
  String get eventEditorLocationLabel;

  /// Action of the empty Event Location.
  ///
  /// In en, this message translates to:
  /// **'Choose a place or enter an address'**
  String get eventEditorLocationChoose;

  /// Changes the Event Location or the Meeting Point.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get eventEditorLocationChange;

  /// Shown for an address typed without a map point.
  ///
  /// In en, this message translates to:
  /// **'The map point is not set yet'**
  String get eventEditorLocationNoPoint;

  /// Label of the Meeting Point field (BRQ-04 R6).
  ///
  /// In en, this message translates to:
  /// **'Meeting point (optional)'**
  String get eventEditorMeetingPointLabel;

  /// Action of the empty Meeting Point.
  ///
  /// In en, this message translates to:
  /// **'Add a meeting point'**
  String get eventEditorMeetingPointAdd;

  /// Removes the Meeting Point.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get eventEditorMeetingPointRemove;

  /// Label of the Meeting Point note.
  ///
  /// In en, this message translates to:
  /// **'Note for the meeting point'**
  String get eventEditorMeetingNoteLabel;

  /// Heading of the photos section (BRQ-04 R7).
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get eventEditorPhotosLabel;

  /// Hint of the photos section.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 photos, JPEG, PNG or HEIC, up to 10 MB each. The first one is the cover.'**
  String get eventEditorPhotosHint;

  /// Opens the device picker.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get eventEditorPhotosAdd;

  /// Label of the one optional description (alt text) of all photos of the event (BRQ-04 R7; founder decision 2026-12-05).
  ///
  /// In en, this message translates to:
  /// **'Photos description'**
  String get eventEditorPhotosAltLabel;

  /// Helper of the photos description field.
  ///
  /// In en, this message translates to:
  /// **'Optional. One description for all photos: what they show, for people who cannot see them.'**
  String get eventEditorPhotosAltHelper;

  /// Label of the first photo.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get eventEditorPhotoCover;

  /// Moves the selected photo one place earlier in the row; the first photo is the cover.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get eventEditorPhotoMoveLeft;

  /// Moves the selected photo one place later in the row.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get eventEditorPhotoMoveRight;

  /// Screen-reader name of a photo thumbnail that has no description yet.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {total}'**
  String eventEditorPhotoPosition(int index, int total);

  /// Removes a photo from the event.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get eventEditorPhotoRemove;

  /// A photo that is being uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploading {filename}'**
  String eventEditorPhotoUploading(String filename);

  /// Reason: file over the limit.
  ///
  /// In en, this message translates to:
  /// **'{filename} is over 10 MB'**
  String eventEditorPhotoTooLarge(String filename);

  /// Reason: format not allowed.
  ///
  /// In en, this message translates to:
  /// **'{filename} is not a JPEG, PNG or HEIC photo'**
  String eventEditorPhotoUnsupported(String filename);

  /// Reason: the content check rejected the image (BRQ-04 A17).
  ///
  /// In en, this message translates to:
  /// **'{filename} could not be used and was removed'**
  String eventEditorPhotoUnreadable(String filename);

  /// Reason: the upload failed.
  ///
  /// In en, this message translates to:
  /// **'{filename} did not upload. Try adding it again.'**
  String eventEditorPhotoFailed(String filename);

  /// Dismisses a refused photo.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get eventEditorPhotoDismiss;

  /// Publish button of the event form (BRQ-04 S1.4).
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get eventEditorPublish;

  /// Shown when Publish finds invalid fields (BRQ-04 A2).
  ///
  /// In en, this message translates to:
  /// **'Fix the highlighted fields. Your draft is kept.'**
  String get eventEditorPublishFixFields;

  /// Snackbar after a Private Event was published (BRQ-04 AC1).
  ///
  /// In en, this message translates to:
  /// **'Event published'**
  String get eventEditorPublished;

  /// Snackbar after a Public Event went to review (BRQ-04 S4, AC9).
  ///
  /// In en, this message translates to:
  /// **'Sent for review. We will notify you when it is decided.'**
  String get eventEditorUnderReview;

  /// Title of the organizing restriction dialog (BRQ-04 A24).
  ///
  /// In en, this message translates to:
  /// **'You cannot publish events now'**
  String get eventEditorRestrictedTitle;

  /// Description of the organizing restriction dialog when the server gives no reason.
  ///
  /// In en, this message translates to:
  /// **'Organizing is restricted on your account. Your draft is kept.'**
  String get eventEditorRestrictedDescription;

  /// Opens the appeal of the restriction.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get eventEditorRestrictedAppeal;

  /// Closes the restriction dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get eventEditorRestrictedClose;

  /// Title of the stop-word refusal (BRQ-04 S5.2, AC11).
  ///
  /// In en, this message translates to:
  /// **'Publication refused'**
  String get eventEditorProhibitedTitle;

  /// Description of the stop-word refusal, citing rule P19.
  ///
  /// In en, this message translates to:
  /// **'The title or description breaks rule P19 of the Community Rules: events for sexual purposes or dating are not allowed. Change the text and try again.'**
  String get eventEditorProhibitedDescription;

  /// Closes the stop-word refusal.
  ///
  /// In en, this message translates to:
  /// **'Edit the text'**
  String get eventEditorProhibitedEdit;

  /// Shown when the server refuses an attached photo.
  ///
  /// In en, this message translates to:
  /// **'A photo cannot be used. Remove it and add it again.'**
  String get eventEditorPhotoInvalid;

  /// Error of an address typed without a map point.
  ///
  /// In en, this message translates to:
  /// **'Choose the address from the search so the map point is set'**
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

  /// Title of the form when an own event is edited (BRQ-04 S2).
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEditTitle;

  /// Save button when an own event is edited.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventEditorSave;

  /// Snackbar after an edit was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get eventEditorSaved;

  /// Snackbar when the edited text matched a stop word (BRQ-04 A16).
  ///
  /// In en, this message translates to:
  /// **'Saved. The event is hidden until a moderator reviews the new text.'**
  String get eventEditorSavedHidden;

  /// Title of the notice before a schedule or place change (BRQ-04 S2.2, AC5).
  ///
  /// In en, this message translates to:
  /// **'Participants will be told'**
  String get eventEditNoticeTitle;

  /// Description of the notice before a schedule or place change.
  ///
  /// In en, this message translates to:
  /// **'You changed the date, time or place. People who joined or wait are notified, their confirmations reset, and they can leave without a penalty for 24 hours.'**
  String get eventEditNoticeDescription;

  /// Confirms the edit after the notice.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get eventEditNoticeConfirm;

  /// Closes the notice without saving.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get eventEditNoticeKeep;

  /// Refusal of BRQ-04 A9, AC6.
  ///
  /// In en, this message translates to:
  /// **'The number of people cannot be below the number who joined.'**
  String get eventEditErrorCapacity;

  /// Refusal of BRQ-04 A9.
  ///
  /// In en, this message translates to:
  /// **'A restriction cannot be added after people joined. Cancel the event and create it again.'**
  String get eventEditErrorRestriction;

  /// Refusal when the event started or is not editable.
  ///
  /// In en, this message translates to:
  /// **'This event can no longer be edited.'**
  String get eventEditErrorNotEditable;

  /// Title when the event to edit could not be read.
  ///
  /// In en, this message translates to:
  /// **'The event did not load'**
  String get eventEditLoadErrorTitle;

  /// Retry of the failed load.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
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

  /// Heading of the join request list (BRQ-05 S2).
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get eventRequestsTitle;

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

  /// Heading of the roster (BRQ-05 S4 step 2).
  ///
  /// In en, this message translates to:
  /// **'Who is coming'**
  String get eventRosterTitle;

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

  /// Heading of the waitlist (BRQ-05 S3).
  ///
  /// In en, this message translates to:
  /// **'Waitlist'**
  String get eventWaitlistTitle;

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
