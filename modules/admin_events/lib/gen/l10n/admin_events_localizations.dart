// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_events_localizations_en.dart';
import 'admin_events_localizations_kk.dart';
import 'admin_events_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminEventsLocalizations
/// returned by `AdminEventsLocalizations.of(context)`.
///
/// Applications need to include `AdminEventsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_events_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminEventsLocalizations.localizationsDelegates,
///   supportedLocales: AdminEventsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminEventsLocalizations.supportedLocales
/// property.
abstract class AdminEventsLocalizations {
  AdminEventsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminEventsLocalizations of(BuildContext context) {
    return Localizations.of<AdminEventsLocalizations>(
      context,
      AdminEventsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminEventsLocalizations> delegate =
      _AdminEventsLocalizationsDelegate();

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

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventsDescription.
  ///
  /// In en, this message translates to:
  /// **'Find any Public or Private Event.'**
  String get eventsDescription;

  /// No description provided for @eventsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTableLabel;

  /// No description provided for @eventsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search events by id or title'**
  String get eventsSearchLabel;

  /// No description provided for @eventsSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Event id or title'**
  String get eventsSearchPlaceholder;

  /// No description provided for @eventsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get eventsRefresh;

  /// No description provided for @eventsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventsRetry;

  /// No description provided for @eventsFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get eventsFilters;

  /// No description provided for @eventsFiltersWithCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String eventsFiltersWithCount(int count);

  /// No description provided for @eventsFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the list'**
  String get eventsFiltersSubtitle;

  /// No description provided for @eventsFiltersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get eventsFiltersReset;

  /// No description provided for @eventsFiltersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get eventsFiltersApply;

  /// No description provided for @eventsFilterCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get eventsFilterCancel;

  /// No description provided for @eventsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eventsFilterAll;

  /// No description provided for @eventsFilterState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get eventsFilterState;

  /// No description provided for @eventsFilterKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get eventsFilterKind;

  /// No description provided for @eventsFilterPostReviewFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged after publication'**
  String get eventsFilterPostReviewFlagged;

  /// No description provided for @eventsFilterOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer id'**
  String get eventsFilterOrganizer;

  /// No description provided for @eventsFilterOrganizerHelper.
  ///
  /// In en, this message translates to:
  /// **'The user id from a profile.'**
  String get eventsFilterOrganizerHelper;

  /// No description provided for @eventsFilterStartRange.
  ///
  /// In en, this message translates to:
  /// **'Start between'**
  String get eventsFilterStartRange;

  /// No description provided for @eventsColumnTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventsColumnTitle;

  /// No description provided for @eventsColumnOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get eventsColumnOrganizer;

  /// No description provided for @eventsColumnStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get eventsColumnStart;

  /// No description provided for @eventsColumnCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get eventsColumnCreated;

  /// No description provided for @eventsColumnReviewDue.
  ///
  /// In en, this message translates to:
  /// **'Review due'**
  String get eventsColumnReviewDue;

  /// No description provided for @eventsColumnState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get eventsColumnState;

  /// No description provided for @eventsColumnFlags.
  ///
  /// In en, this message translates to:
  /// **'Review flags'**
  String get eventsColumnFlags;

  /// No description provided for @eventsFlagAlwaysReview.
  ///
  /// In en, this message translates to:
  /// **'Always reviewed'**
  String get eventsFlagAlwaysReview;

  /// No description provided for @eventsFlagPostReview.
  ///
  /// In en, this message translates to:
  /// **'Flagged after publication'**
  String get eventsFlagPostReview;

  /// No description provided for @eventsEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get eventsEmptyValue;

  /// No description provided for @eventsDeletedUser.
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get eventsDeletedUser;

  /// No description provided for @eventsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No events'**
  String get eventsEmptyTitle;

  /// No description provided for @eventsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'There are no events yet.'**
  String get eventsEmptyDescription;

  /// No description provided for @eventsEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'No event matches the search and filters.'**
  String get eventsEmptyFilteredDescription;

  /// No description provided for @eventsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Events did not load'**
  String get eventsErrorTitle;

  /// No description provided for @eventsErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get eventsErrorDescription;

  /// No description provided for @eventsOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get eventsOfflineTitle;

  /// No description provided for @eventsOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check the connection and try again.'**
  String get eventsOfflineDescription;

  /// No description provided for @eventsError.
  ///
  /// In en, this message translates to:
  /// **'The events could not be loaded.'**
  String get eventsError;

  /// No description provided for @eventsErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'The search or the filters are not valid.'**
  String get eventsErrorInvalid;

  /// No description provided for @eventsErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Not available for your role.'**
  String get eventsErrorForbidden;

  /// No description provided for @eventsPagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String eventsPagination(int page, int pages);

  /// No description provided for @eventKindPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get eventKindPublic;

  /// No description provided for @eventKindPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get eventKindPrivate;

  /// No description provided for @eventStateDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get eventStateDraft;

  /// No description provided for @eventStateUnderReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get eventStateUnderReview;

  /// No description provided for @eventStatePublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get eventStatePublished;

  /// No description provided for @eventStateHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get eventStateHidden;

  /// No description provided for @eventStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get eventStateCancelled;

  /// No description provided for @eventStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get eventStateCompleted;

  /// No description provided for @eventReviewReasonPilot.
  ///
  /// In en, this message translates to:
  /// **'Pilot period'**
  String get eventReviewReasonPilot;

  /// No description provided for @eventReviewReasonTwoPerson.
  ///
  /// In en, this message translates to:
  /// **'Two-person event'**
  String get eventReviewReasonTwoPerson;

  /// No description provided for @eventReviewReasonGenderRestricted.
  ///
  /// In en, this message translates to:
  /// **'Gender restriction'**
  String get eventReviewReasonGenderRestricted;

  /// No description provided for @eventReviewReasonStopWordAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Stop word, unclear'**
  String get eventReviewReasonStopWordAmbiguous;

  /// No description provided for @eventReviewReasonStopWordAutoHidden.
  ///
  /// In en, this message translates to:
  /// **'Stop word, hidden automatically'**
  String get eventReviewReasonStopWordAutoHidden;

  /// No description provided for @eventJoinOpen.
  ///
  /// In en, this message translates to:
  /// **'Open joining'**
  String get eventJoinOpen;

  /// No description provided for @eventJoinApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval needed'**
  String get eventJoinApproval;

  /// No description provided for @eventLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get eventLanguageRu;

  /// No description provided for @eventLanguageKk.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get eventLanguageKk;

  /// No description provided for @eventLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get eventLanguageEn;

  /// No description provided for @eventLanguageOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventLanguageOther;

  /// No description provided for @eventGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get eventGenderFemale;

  /// No description provided for @eventGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get eventGenderMale;

  /// No description provided for @eventActorOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get eventActorOrganizer;

  /// No description provided for @eventActorModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get eventActorModerator;

  /// No description provided for @eventActorSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get eventActorSystem;

  /// No description provided for @eventRecordingPending.
  ///
  /// In en, this message translates to:
  /// **'Not recorded yet'**
  String get eventRecordingPending;

  /// No description provided for @eventRecordingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get eventRecordingRecorded;

  /// No description provided for @eventRecordingNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get eventRecordingNotRecorded;

  /// No description provided for @eventYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get eventYes;

  /// No description provided for @eventNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get eventNo;

  /// No description provided for @eventLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the event'**
  String get eventLoading;

  /// No description provided for @eventRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get eventRefresh;

  /// No description provided for @eventBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get eventBack;

  /// No description provided for @eventNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Event not found'**
  String get eventNotFoundTitle;

  /// No description provided for @eventNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed or the id is wrong.'**
  String get eventNotFoundDescription;

  /// No description provided for @eventSectionOverview.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get eventSectionOverview;

  /// No description provided for @eventSectionReview.
  ///
  /// In en, this message translates to:
  /// **'Review routing'**
  String get eventSectionReview;

  /// No description provided for @eventSectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Return, hiding and cancellation'**
  String get eventSectionStatus;

  /// No description provided for @eventSectionContent.
  ///
  /// In en, this message translates to:
  /// **'Description and photos'**
  String get eventSectionContent;

  /// No description provided for @eventSectionHistory.
  ///
  /// In en, this message translates to:
  /// **'State history'**
  String get eventSectionHistory;

  /// No description provided for @eventSectionChanges.
  ///
  /// In en, this message translates to:
  /// **'Edits'**
  String get eventSectionChanges;

  /// No description provided for @eventIdValue.
  ///
  /// In en, this message translates to:
  /// **'Event id: {id}'**
  String eventIdValue(String id);

  /// No description provided for @eventFactOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get eventFactOrganizer;

  /// No description provided for @eventFactCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get eventFactCategory;

  /// No description provided for @eventFactLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get eventFactLanguages;

  /// No description provided for @eventFactWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get eventFactWhen;

  /// No description provided for @eventFactCity.
  ///
  /// In en, this message translates to:
  /// **'City and district'**
  String get eventFactCity;

  /// No description provided for @eventFactAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get eventFactAddress;

  /// No description provided for @eventFactPrivateAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (shown to staff only)'**
  String get eventFactPrivateAddress;

  /// No description provided for @eventFactMeetingPoint.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get eventFactMeetingPoint;

  /// No description provided for @eventFactCapacity.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get eventFactCapacity;

  /// No description provided for @eventFactJoinPolicy.
  ///
  /// In en, this message translates to:
  /// **'Joining'**
  String get eventFactJoinPolicy;

  /// No description provided for @eventFactCounts.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get eventFactCounts;

  /// No description provided for @eventCountsValue.
  ///
  /// In en, this message translates to:
  /// **'{going} going, {confirmed} confirmed, {waitlist} waitlisted, {pending} pending'**
  String eventCountsValue(int going, int confirmed, int waitlist, int pending);

  /// No description provided for @eventFactRecording.
  ///
  /// In en, this message translates to:
  /// **'Attendance recording'**
  String get eventFactRecording;

  /// No description provided for @eventFactCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get eventFactCreated;

  /// No description provided for @eventFactFirstPublished.
  ///
  /// In en, this message translates to:
  /// **'First published'**
  String get eventFactFirstPublished;

  /// No description provided for @eventFactRestriction.
  ///
  /// In en, this message translates to:
  /// **'Age and gender restriction'**
  String get eventFactRestriction;

  /// No description provided for @eventRestrictionAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Age: {min} to {max}'**
  String eventRestrictionAgeRange(int min, int max);

  /// No description provided for @eventRestrictionAgeFrom.
  ///
  /// In en, this message translates to:
  /// **'Age: from {min}'**
  String eventRestrictionAgeFrom(int min);

  /// No description provided for @eventRestrictionAgeTo.
  ///
  /// In en, this message translates to:
  /// **'Age: up to {max}'**
  String eventRestrictionAgeTo(int max);

  /// No description provided for @eventRestrictionGender.
  ///
  /// In en, this message translates to:
  /// **'gender: {gender}'**
  String eventRestrictionGender(String gender);

  /// No description provided for @eventRestrictionReason.
  ///
  /// In en, this message translates to:
  /// **'reason: {reason}'**
  String eventRestrictionReason(String reason);

  /// No description provided for @eventRangeSameDay.
  ///
  /// In en, this message translates to:
  /// **'{date}, {from} - {to}'**
  String eventRangeSameDay(String date, String from, String to);

  /// No description provided for @eventOpenOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Open the Organizer\'s profile'**
  String get eventOpenOrganizer;

  /// No description provided for @eventReviewReasons.
  ///
  /// In en, this message translates to:
  /// **'Review reasons'**
  String get eventReviewReasons;

  /// No description provided for @eventReviewAlways.
  ///
  /// In en, this message translates to:
  /// **'Always reviewed'**
  String get eventReviewAlways;

  /// No description provided for @eventReviewRequested.
  ///
  /// In en, this message translates to:
  /// **'Review requested'**
  String get eventReviewRequested;

  /// No description provided for @eventReviewTarget.
  ///
  /// In en, this message translates to:
  /// **'Target deadline'**
  String get eventReviewTarget;

  /// No description provided for @eventReviewMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum deadline'**
  String get eventReviewMaximum;

  /// No description provided for @eventReviewPostFlag.
  ///
  /// In en, this message translates to:
  /// **'Flagged after publication'**
  String get eventReviewPostFlag;

  /// No description provided for @eventReviewRound.
  ///
  /// In en, this message translates to:
  /// **'Review round'**
  String get eventReviewRound;

  /// No description provided for @eventOpenReviewCase.
  ///
  /// In en, this message translates to:
  /// **'Open the review case'**
  String get eventOpenReviewCase;

  /// No description provided for @eventReturnReason.
  ///
  /// In en, this message translates to:
  /// **'Return reason'**
  String get eventReturnReason;

  /// No description provided for @eventHiddenReason.
  ///
  /// In en, this message translates to:
  /// **'Hiding reason'**
  String get eventHiddenReason;

  /// No description provided for @eventRemovedAt.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get eventRemovedAt;

  /// No description provided for @eventUnpublishedByAccount.
  ///
  /// In en, this message translates to:
  /// **'Unpublished because of the account status'**
  String get eventUnpublishedByAccount;

  /// No description provided for @eventCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by'**
  String get eventCancelledBy;

  /// No description provided for @eventCancelledAt.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get eventCancelledAt;

  /// No description provided for @eventCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Cancellation reason'**
  String get eventCancelReason;

  /// No description provided for @eventCancelCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted in reputation'**
  String get eventCancelCounted;

  /// No description provided for @eventHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No steps yet.'**
  String get eventHistoryEmpty;

  /// No description provided for @eventHistoryFrom.
  ///
  /// In en, this message translates to:
  /// **'From: {state}'**
  String eventHistoryFrom(String state);

  /// No description provided for @eventChangesEmpty.
  ///
  /// In en, this message translates to:
  /// **'The event was not edited after publication.'**
  String get eventChangesEmpty;

  /// No description provided for @eventChangeEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get eventChangeEdited;

  /// No description provided for @eventChangeWithinTwoHours.
  ///
  /// In en, this message translates to:
  /// **'Within two hours of the start'**
  String get eventChangeWithinTwoHours;

  /// No description provided for @eventChangeCountedAsCancellation.
  ///
  /// In en, this message translates to:
  /// **'Counted as a cancellation'**
  String get eventChangeCountedAsCancellation;

  /// No description provided for @eventOpenCase.
  ///
  /// In en, this message translates to:
  /// **'Open the case'**
  String get eventOpenCase;

  /// No description provided for @eventTabsLabel.
  ///
  /// In en, this message translates to:
  /// **'Event sections'**
  String get eventTabsLabel;

  /// No description provided for @eventTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get eventTabDetails;

  /// No description provided for @eventTabAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get eventTabAttendance;

  /// No description provided for @attendanceLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the attendance'**
  String get attendanceLoading;

  /// No description provided for @attendanceErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance did not load'**
  String get attendanceErrorTitle;

  /// No description provided for @attendanceUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance is not available'**
  String get attendanceUnavailableTitle;

  /// No description provided for @attendanceUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'A cancelled or unpublished event has no attendance.'**
  String get attendanceUnavailableDescription;

  /// No description provided for @attendanceInsideWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Read-only until {time}'**
  String attendanceInsideWindowTitle(String time);

  /// No description provided for @attendanceInsideWindowMessage.
  ///
  /// In en, this message translates to:
  /// **'The Organizer corrects the records in the app until the event ends plus 24 hours. Staff can correct them after that.'**
  String get attendanceInsideWindowMessage;

  /// No description provided for @attendanceRoleReadOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your role reads attendance only'**
  String get attendanceRoleReadOnlyTitle;

  /// No description provided for @attendanceRoleReadOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Moderators and administrators correct the records.'**
  String get attendanceRoleReadOnlyMessage;

  /// No description provided for @attendanceFactWindow.
  ///
  /// In en, this message translates to:
  /// **'The Organizer\'s window closes'**
  String get attendanceFactWindow;

  /// No description provided for @attendanceFactRecords.
  ///
  /// In en, this message translates to:
  /// **'Participant records'**
  String get attendanceFactRecords;

  /// No description provided for @attendanceFactConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Confirmations'**
  String get attendanceFactConfirmations;

  /// No description provided for @attendanceTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance of the event'**
  String get attendanceTableLabel;

  /// No description provided for @attendanceColumnPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get attendanceColumnPerson;

  /// No description provided for @attendanceColumnRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get attendanceColumnRecord;

  /// No description provided for @attendanceColumnMethods.
  ///
  /// In en, this message translates to:
  /// **'Methods'**
  String get attendanceColumnMethods;

  /// No description provided for @attendanceColumnCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get attendanceColumnCreatedBy;

  /// No description provided for @attendanceColumnCorrections.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get attendanceColumnCorrections;

  /// No description provided for @attendanceNoCorrections.
  ///
  /// In en, this message translates to:
  /// **'No corrections'**
  String get attendanceNoCorrections;

  /// No description provided for @attendanceEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No participants'**
  String get attendanceEmptyTitle;

  /// No description provided for @attendanceEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Nobody has joined this event.'**
  String get attendanceEmptyDescription;

  /// No description provided for @attendanceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get attendanceRecorded;

  /// No description provided for @attendanceNoRecord.
  ///
  /// In en, this message translates to:
  /// **'No record'**
  String get attendanceNoRecord;

  /// No description provided for @attendanceMethodQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get attendanceMethodQr;

  /// No description provided for @attendanceMethodCheckoff.
  ///
  /// In en, this message translates to:
  /// **'Check-off by the Organizer'**
  String get attendanceMethodCheckoff;

  /// No description provided for @attendanceMethodModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get attendanceMethodModerator;

  /// No description provided for @attendanceMethodAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get attendanceMethodAuthor;

  /// No description provided for @attendanceActorParticipant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get attendanceActorParticipant;

  /// No description provided for @attendanceActor.
  ///
  /// In en, this message translates to:
  /// **'{name} ({role})'**
  String attendanceActor(String name, String role);

  /// No description provided for @attendanceOrganizerRow.
  ///
  /// In en, this message translates to:
  /// **'{name} (Organizer)'**
  String attendanceOrganizerRow(String name);

  /// No description provided for @attendanceAuthorLocked.
  ///
  /// In en, this message translates to:
  /// **'Automatic record, read-only'**
  String get attendanceAuthorLocked;

  /// No description provided for @attendanceCorrectionAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get attendanceCorrectionAdded;

  /// No description provided for @attendanceCorrectionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get attendanceCorrectionRemoved;

  /// No description provided for @attendanceCorrectionFromCase.
  ///
  /// In en, this message translates to:
  /// **'From a dispute case'**
  String get attendanceCorrectionFromCase;

  /// No description provided for @attendanceColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get attendanceColumnActions;

  /// No description provided for @attendanceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get attendanceAdd;

  /// No description provided for @attendanceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove record'**
  String get attendanceRemove;

  /// No description provided for @attendanceAddSemantics.
  ///
  /// In en, this message translates to:
  /// **'Add an attendance record for {name}'**
  String attendanceAddSemantics(String name);

  /// No description provided for @attendanceRemoveSemantics.
  ///
  /// In en, this message translates to:
  /// **'Remove the attendance record of {name}'**
  String attendanceRemoveSemantics(String name);

  /// No description provided for @attendanceCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get attendanceCancel;

  /// No description provided for @attendanceAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a record for {name}'**
  String attendanceAddTitle(String name);

  /// No description provided for @attendanceRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the record of {name}'**
  String attendanceRemoveTitle(String name);

  /// No description provided for @attendanceAddDescription.
  ///
  /// In en, this message translates to:
  /// **'The record is added with the method moderator. Reliability, the attendance rate and the metrics are recalculated by the server. The correction is logged and cannot be edited or deleted.'**
  String get attendanceAddDescription;

  /// No description provided for @attendanceRemoveDescription.
  ///
  /// In en, this message translates to:
  /// **'The record is removed. Reliability, the attendance rate and the metrics are recalculated by the server. The correction is logged and cannot be edited or deleted.'**
  String get attendanceRemoveDescription;

  /// No description provided for @attendanceReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get attendanceReasonLabel;

  /// No description provided for @attendanceReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'Say why the record changes, 5 to 500 characters.'**
  String get attendanceReasonHelper;

  /// No description provided for @attendanceCorrectionReasonError.
  ///
  /// In en, this message translates to:
  /// **'Write a reason of 5 to 500 characters.'**
  String get attendanceCorrectionReasonError;

  /// No description provided for @attendanceLinkedToCase.
  ///
  /// In en, this message translates to:
  /// **'The correction is linked to the dispute case.'**
  String get attendanceLinkedToCase;

  /// No description provided for @attendanceCorrectionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The record was not changed'**
  String get attendanceCorrectionErrorTitle;

  /// No description provided for @attendanceCorrectionError.
  ///
  /// In en, this message translates to:
  /// **'The correction could not be saved. Try again in a moment.'**
  String get attendanceCorrectionError;

  /// No description provided for @attendanceErrorNotParticipant.
  ///
  /// In en, this message translates to:
  /// **'This person was not a participant of the event, so they cannot get a record.'**
  String get attendanceErrorNotParticipant;

  /// No description provided for @attendanceErrorAuthorLocked.
  ///
  /// In en, this message translates to:
  /// **'The Organizer\'s automatic record cannot be changed.'**
  String get attendanceErrorAuthorLocked;

  /// No description provided for @attendanceErrorAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This person already has a record. The tab is reloaded.'**
  String get attendanceErrorAlreadyExists;

  /// No description provided for @attendanceErrorRecordNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person has no record to remove. The tab is reloaded.'**
  String get attendanceErrorRecordNotFound;

  /// No description provided for @attendanceErrorWindowOpen.
  ///
  /// In en, this message translates to:
  /// **'The Organizer can still correct the records in the app. The tab is reloaded.'**
  String get attendanceErrorWindowOpen;

  /// No description provided for @attendanceErrorCaseLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'The dispute case does not match this event.'**
  String get attendanceErrorCaseLinkInvalid;

  /// No description provided for @attendanceAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Record added.'**
  String get attendanceAddedSnackbar;

  /// No description provided for @attendanceRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Record removed.'**
  String get attendanceRemovedSnackbar;

  /// No description provided for @attendanceFromCaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Opened from a dispute case'**
  String get attendanceFromCaseTitle;

  /// No description provided for @attendanceFromCaseMessage.
  ///
  /// In en, this message translates to:
  /// **'Corrections are linked to the case. Return to it to reply to the reporter within its deadline.'**
  String get attendanceFromCaseMessage;

  /// No description provided for @attendanceReturnToCase.
  ///
  /// In en, this message translates to:
  /// **'Return to the case'**
  String get attendanceReturnToCase;

  /// No description provided for @eventCancelCodeWeatherOrForceMajeure.
  ///
  /// In en, this message translates to:
  /// **'Weather or force majeure'**
  String get eventCancelCodeWeatherOrForceMajeure;

  /// No description provided for @eventCancelCodeNotEnoughParticipants.
  ///
  /// In en, this message translates to:
  /// **'Not enough participants'**
  String get eventCancelCodeNotEnoughParticipants;

  /// No description provided for @eventCancelCodeOrganizerCannotAttend.
  ///
  /// In en, this message translates to:
  /// **'The organizer cannot attend'**
  String get eventCancelCodeOrganizerCannotAttend;

  /// No description provided for @eventCancelCodeVenueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The venue is unavailable'**
  String get eventCancelCodeVenueUnavailable;

  /// No description provided for @eventCancelCodeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventCancelCodeOther;

  /// No description provided for @eventCancelCodeAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'The account was deleted'**
  String get eventCancelCodeAccountDeleted;

  /// No description provided for @eventCancelCodeModeratorDecision.
  ///
  /// In en, this message translates to:
  /// **'Moderator decision'**
  String get eventCancelCodeModeratorDecision;

  /// No description provided for @eventCancelReasonText.
  ///
  /// In en, this message translates to:
  /// **'Cancellation comment'**
  String get eventCancelReasonText;

  /// No description provided for @eventDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Event {id}'**
  String eventDocumentTitle(String id);
}

class _AdminEventsLocalizationsDelegate
    extends LocalizationsDelegate<AdminEventsLocalizations> {
  const _AdminEventsLocalizationsDelegate();

  @override
  Future<AdminEventsLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminEventsLocalizations>(
      lookupAdminEventsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminEventsLocalizationsDelegate old) => false;
}

AdminEventsLocalizations lookupAdminEventsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminEventsLocalizationsEn();
    case 'kk':
      return AdminEventsLocalizationsKk();
    case 'ru':
      return AdminEventsLocalizationsRu();
  }

  throw FlutterError(
    'AdminEventsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
