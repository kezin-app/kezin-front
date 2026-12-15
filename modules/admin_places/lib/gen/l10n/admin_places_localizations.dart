// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_places_localizations_en.dart';
import 'admin_places_localizations_kk.dart';
import 'admin_places_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminPlacesLocalizations
/// returned by `AdminPlacesLocalizations.of(context)`.
///
/// Applications need to include `AdminPlacesLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_places_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminPlacesLocalizations.localizationsDelegates,
///   supportedLocales: AdminPlacesLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminPlacesLocalizations.supportedLocales
/// property.
abstract class AdminPlacesLocalizations {
  AdminPlacesLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminPlacesLocalizations of(BuildContext context) {
    return Localizations.of<AdminPlacesLocalizations>(
      context,
      AdminPlacesLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminPlacesLocalizations> delegate =
      _AdminPlacesLocalizationsDelegate();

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

  /// No description provided for @placesTitle.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get placesTitle;

  /// No description provided for @placesDescription.
  ///
  /// In en, this message translates to:
  /// **'The catalog of popular places that Organizers pick for their events.'**
  String get placesDescription;

  /// No description provided for @placesTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Places table'**
  String get placesTableLabel;

  /// No description provided for @placesArchiveNotice.
  ///
  /// In en, this message translates to:
  /// **'An archived place disappears from the picker. Events that already use it keep their address.'**
  String get placesArchiveNotice;

  /// No description provided for @placesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get placesRefresh;

  /// No description provided for @placesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get placesRetry;

  /// No description provided for @placesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get placesFilterAll;

  /// No description provided for @placesFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get placesFilterActive;

  /// No description provided for @placesFilterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get placesFilterArchived;

  /// No description provided for @placesFilterNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed for 90 days only'**
  String get placesFilterNotConfirmed;

  /// No description provided for @placesColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placesColumnName;

  /// No description provided for @placesColumnKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get placesColumnKind;

  /// No description provided for @placesColumnState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get placesColumnState;

  /// No description provided for @placesColumnConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Info confirmed'**
  String get placesColumnConfirmed;

  /// No description provided for @placesColumnUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last change'**
  String get placesColumnUpdated;

  /// No description provided for @placesColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get placesColumnActions;

  /// No description provided for @placesActionsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String placesActionsSemantics(String name);

  /// No description provided for @placeKindNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get placeKindNature;

  /// No description provided for @placeKindVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get placeKindVenue;

  /// No description provided for @placeSubtypeMountain.
  ///
  /// In en, this message translates to:
  /// **'Mountain'**
  String get placeSubtypeMountain;

  /// No description provided for @placeSubtypeTrail.
  ///
  /// In en, this message translates to:
  /// **'Trail'**
  String get placeSubtypeTrail;

  /// No description provided for @placeSubtypePark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get placeSubtypePark;

  /// No description provided for @placeSubtypeLake.
  ///
  /// In en, this message translates to:
  /// **'Lake'**
  String get placeSubtypeLake;

  /// No description provided for @placeSubtypeCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get placeSubtypeCafe;

  /// No description provided for @placeSubtypeAnticafe.
  ///
  /// In en, this message translates to:
  /// **'Anticafe'**
  String get placeSubtypeAnticafe;

  /// No description provided for @placeSubtypeSportsHall.
  ///
  /// In en, this message translates to:
  /// **'Sports hall'**
  String get placeSubtypeSportsHall;

  /// No description provided for @placeSubtypeStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get placeSubtypeStudio;

  /// No description provided for @placeSubtypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get placeSubtypeOther;

  /// No description provided for @placeStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get placeStateActive;

  /// No description provided for @placeStateArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get placeStateArchived;

  /// No description provided for @placeConfirmedOn.
  ///
  /// In en, this message translates to:
  /// **'Info confirmed on {date}'**
  String placeConfirmedOn(String date);

  /// No description provided for @placeNeverConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Info never confirmed'**
  String get placeNeverConfirmed;

  /// No description provided for @placeNotConfirmed90Days.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed for 90 days'**
  String get placeNotConfirmed90Days;

  /// No description provided for @placesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No places'**
  String get placesEmptyTitle;

  /// No description provided for @placesEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'No place matches these filters.'**
  String get placesEmptyDescription;

  /// No description provided for @placesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Places did not load'**
  String get placesErrorTitle;

  /// No description provided for @placesErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get placesErrorDescription;

  /// No description provided for @placesOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get placesOfflineTitle;

  /// No description provided for @placesOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and try again.'**
  String get placesOfflineDescription;

  /// No description provided for @placesPagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String placesPagination(int page, int pages);

  /// No description provided for @placesArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get placesArchive;

  /// No description provided for @placesRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get placesRestore;

  /// No description provided for @placesArchiveSemantics.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}'**
  String placesArchiveSemantics(String name);

  /// No description provided for @placesRestoreSemantics.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String placesRestoreSemantics(String name);

  /// No description provided for @placesArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this place?'**
  String get placesArchiveTitle;

  /// No description provided for @placesArchiveDescription.
  ///
  /// In en, this message translates to:
  /// **'The place disappears from the picker. Events that already use it keep their address and place card.'**
  String get placesArchiveDescription;

  /// No description provided for @placesRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this place?'**
  String get placesRestoreTitle;

  /// No description provided for @placesRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'The place returns to the picker.'**
  String get placesRestoreDescription;

  /// No description provided for @placesReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get placesReasonLabel;

  /// No description provided for @placesReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'5 to 1000 characters. The server logs it with your name and the time.'**
  String get placesReasonHelper;

  /// No description provided for @placesReasonError.
  ///
  /// In en, this message translates to:
  /// **'Enter 5 to 1000 characters.'**
  String get placesReasonError;

  /// No description provided for @placesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get placesCancel;

  /// No description provided for @placesArchived.
  ///
  /// In en, this message translates to:
  /// **'Place archived'**
  String get placesArchived;

  /// No description provided for @placesRestored.
  ///
  /// In en, this message translates to:
  /// **'Place restored'**
  String get placesRestored;

  /// No description provided for @placesActionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved'**
  String get placesActionErrorTitle;

  /// No description provided for @placesError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get placesError;

  /// No description provided for @placesErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot change places.'**
  String get placesErrorForbidden;

  /// No description provided for @placesErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This place no longer exists.'**
  String get placesErrorNotFound;

  /// No description provided for @placesErrorArchived.
  ///
  /// In en, this message translates to:
  /// **'This place is already archived.'**
  String get placesErrorArchived;

  /// No description provided for @placesErrorNotArchived.
  ///
  /// In en, this message translates to:
  /// **'This place is not in the archive.'**
  String get placesErrorNotArchived;

  /// No description provided for @placesErrorReason.
  ///
  /// In en, this message translates to:
  /// **'Review the reason: it needs 5 to 1000 characters.'**
  String get placesErrorReason;

  /// No description provided for @placesErrorSort.
  ///
  /// In en, this message translates to:
  /// **'This sort order is not available.'**
  String get placesErrorSort;

  /// No description provided for @placesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get placesAdd;

  /// No description provided for @placesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get placesEdit;

  /// No description provided for @placesView.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get placesView;

  /// No description provided for @placesEditSemantics.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String placesEditSemantics(String name);

  /// No description provided for @placesViewSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String placesViewSemantics(String name);

  /// No description provided for @placeFormBack.
  ///
  /// In en, this message translates to:
  /// **'Back to places'**
  String get placeFormBack;

  /// No description provided for @placeFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get placeFormAddTitle;

  /// No description provided for @placeFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get placeFormEditTitle;

  /// No description provided for @placeFormLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the place'**
  String get placeFormLoading;

  /// No description provided for @placeFormLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The place did not load'**
  String get placeFormLoadErrorTitle;

  /// No description provided for @placeFormMissingDescription.
  ///
  /// In en, this message translates to:
  /// **'Go back to the list and pick another place.'**
  String get placeFormMissingDescription;

  /// No description provided for @placeFormReadOnlyRole.
  ///
  /// In en, this message translates to:
  /// **'Your role can read the catalog but not change it.'**
  String get placeFormReadOnlyRole;

  /// No description provided for @placeFormArchivedNotice.
  ///
  /// In en, this message translates to:
  /// **'This place is archived. Restore it from the list to change it.'**
  String get placeFormArchivedNotice;

  /// No description provided for @placeFormConfirmationNotice.
  ///
  /// In en, this message translates to:
  /// **'Changing the hours, the exceptions or the access rules sets the confirmation date to today.'**
  String get placeFormConfirmationNotice;

  /// No description provided for @placeFormOrganizersNotice.
  ///
  /// In en, this message translates to:
  /// **'The server notifies the Organizers of upcoming events that fall outside the new hours, and logs every change with your name and the time.'**
  String get placeFormOrganizersNotice;

  /// No description provided for @placeFormSectionBasics.
  ///
  /// In en, this message translates to:
  /// **'Kind and place'**
  String get placeFormSectionBasics;

  /// No description provided for @placeFormSectionTexts.
  ///
  /// In en, this message translates to:
  /// **'Texts'**
  String get placeFormSectionTexts;

  /// No description provided for @placeFormSectionLocation.
  ///
  /// In en, this message translates to:
  /// **'Address and map point'**
  String get placeFormSectionLocation;

  /// No description provided for @placeFormSectionHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get placeFormSectionHours;

  /// No description provided for @placeFormSectionAccess.
  ///
  /// In en, this message translates to:
  /// **'Access rules'**
  String get placeFormSectionAccess;

  /// No description provided for @placeFormSubtype.
  ///
  /// In en, this message translates to:
  /// **'Subtype'**
  String get placeFormSubtype;

  /// No description provided for @placeFormCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get placeFormCity;

  /// No description provided for @placeFormDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get placeFormDistrict;

  /// No description provided for @placeFormDistrictHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty: the district is taken from the map point.'**
  String get placeFormDistrictHelper;

  /// No description provided for @placeFormLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'RU'**
  String get placeFormLanguageRu;

  /// No description provided for @placeFormLanguageKk.
  ///
  /// In en, this message translates to:
  /// **'KK'**
  String get placeFormLanguageKk;

  /// No description provided for @placeFormLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get placeFormLanguageEn;

  /// No description provided for @placeFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placeFormName;

  /// No description provided for @placeFormShortDescription.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get placeFormShortDescription;

  /// No description provided for @placeFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get placeFormDescription;

  /// No description provided for @placeFormHowToGet.
  ///
  /// In en, this message translates to:
  /// **'How to get there'**
  String get placeFormHowToGet;

  /// No description provided for @placeFormTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get placeFormTips;

  /// No description provided for @placeFormTextHelper.
  ///
  /// In en, this message translates to:
  /// **'Write the Russian text first; Kazakh and English are optional and are never translated automatically.'**
  String get placeFormTextHelper;

  /// No description provided for @placeFormAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get placeFormAddress;

  /// No description provided for @placeFormChooseOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose on the map'**
  String get placeFormChooseOnMap;

  /// No description provided for @placeFormPoint.
  ///
  /// In en, this message translates to:
  /// **'Map point: {lat}, {lng}'**
  String placeFormPoint(String lat, String lng);

  /// No description provided for @placeFormPointMissing.
  ///
  /// In en, this message translates to:
  /// **'No map point chosen yet.'**
  String get placeFormPointMissing;

  /// No description provided for @placeFormPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the place'**
  String get placeFormPickerTitle;

  /// No description provided for @placeFormPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Name or address'**
  String get placeFormPickerSearch;

  /// No description provided for @placeFormPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type at least two letters'**
  String get placeFormPickerSearchHint;

  /// No description provided for @placeFormPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get placeFormPickerEmpty;

  /// No description provided for @placeFormPickerCoordinates.
  ///
  /// In en, this message translates to:
  /// **'{lat}, {lng}'**
  String placeFormPickerCoordinates(String lat, String lng);

  /// No description provided for @placeFormPickerSelected.
  ///
  /// In en, this message translates to:
  /// **'Chosen place'**
  String get placeFormPickerSelected;

  /// No description provided for @placeFormPickerChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose this place'**
  String get placeFormPickerChoose;

  /// No description provided for @placeFormPickerErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The search failed'**
  String get placeFormPickerErrorTitle;

  /// No description provided for @placeFormPickerErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get placeFormPickerErrorMessage;

  /// No description provided for @placeFormPickerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get placeFormPickerConfirm;

  /// No description provided for @placeFormPickerEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get placeFormPickerEmptyValue;

  /// No description provided for @placeFormHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get placeFormHoursTitle;

  /// No description provided for @placeFormHoursHelper.
  ///
  /// In en, this message translates to:
  /// **'Add the intervals a day is open. A day with no interval is closed. A closing time before the opening time means after midnight.'**
  String get placeFormHoursHelper;

  /// No description provided for @placeFormDayClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get placeFormDayClosed;

  /// No description provided for @placeFormAddInterval.
  ///
  /// In en, this message translates to:
  /// **'Add interval'**
  String get placeFormAddInterval;

  /// No description provided for @placeFormAddIntervalSemantics.
  ///
  /// In en, this message translates to:
  /// **'Add an interval on {day}'**
  String placeFormAddIntervalSemantics(String day);

  /// No description provided for @placeFormOpens.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get placeFormOpens;

  /// No description provided for @placeFormCloses.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get placeFormCloses;

  /// No description provided for @placeFormRemoveInterval.
  ///
  /// In en, this message translates to:
  /// **'Remove the interval on {day}'**
  String placeFormRemoveInterval(String day);

  /// No description provided for @placeWeekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get placeWeekdayMonday;

  /// No description provided for @placeWeekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get placeWeekdayTuesday;

  /// No description provided for @placeWeekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get placeWeekdayWednesday;

  /// No description provided for @placeWeekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get placeWeekdayThursday;

  /// No description provided for @placeWeekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get placeWeekdayFriday;

  /// No description provided for @placeWeekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get placeWeekdaySaturday;

  /// No description provided for @placeWeekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get placeWeekdaySunday;

  /// No description provided for @placeFormExceptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exceptions'**
  String get placeFormExceptionsTitle;

  /// No description provided for @placeFormExceptionsHelper.
  ///
  /// In en, this message translates to:
  /// **'Dates on which the hours differ from the week: a holiday, a day off, other hours.'**
  String get placeFormExceptionsHelper;

  /// No description provided for @placeFormAddException.
  ///
  /// In en, this message translates to:
  /// **'Add exception'**
  String get placeFormAddException;

  /// No description provided for @placeFormExceptionDate.
  ///
  /// In en, this message translates to:
  /// **'Exception date'**
  String get placeFormExceptionDate;

  /// No description provided for @placeFormExceptionClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed that day'**
  String get placeFormExceptionClosed;

  /// No description provided for @placeFormExceptionNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get placeFormExceptionNote;

  /// No description provided for @placeFormRemoveException.
  ///
  /// In en, this message translates to:
  /// **'Remove the exception'**
  String get placeFormRemoveException;

  /// No description provided for @placeFormSeasonText.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get placeFormSeasonText;

  /// No description provided for @placeFormSeasonStart.
  ///
  /// In en, this message translates to:
  /// **'Season starts'**
  String get placeFormSeasonStart;

  /// No description provided for @placeFormSeasonEnd.
  ///
  /// In en, this message translates to:
  /// **'Season ends'**
  String get placeFormSeasonEnd;

  /// No description provided for @placeFormEntryText.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get placeFormEntryText;

  /// No description provided for @placeFormPassRequired.
  ///
  /// In en, this message translates to:
  /// **'A pass is required'**
  String get placeFormPassRequired;

  /// No description provided for @placeFormCategories.
  ///
  /// In en, this message translates to:
  /// **'Event categories'**
  String get placeFormCategories;

  /// No description provided for @placeFormCategoriesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get placeFormCategoriesAdd;

  /// No description provided for @placeFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get placeFormSave;

  /// No description provided for @placeFormConfirm.
  ///
  /// In en, this message translates to:
  /// **'Information is still correct'**
  String get placeFormConfirm;

  /// No description provided for @placeFormSaved.
  ///
  /// In en, this message translates to:
  /// **'Place saved'**
  String get placeFormSaved;

  /// No description provided for @placeFormConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The confirmation date is now today'**
  String get placeFormConfirmed;

  /// No description provided for @placeFormSaveErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The place was not saved'**
  String get placeFormSaveErrorTitle;

  /// No description provided for @placeFormConfirmErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The date was not confirmed'**
  String get placeFormConfirmErrorTitle;

  /// No description provided for @placeFormIssuesSummary.
  ///
  /// In en, this message translates to:
  /// **'Some fields need your attention. They are marked in the form.'**
  String get placeFormIssuesSummary;

  /// No description provided for @placeFormIssueRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get placeFormIssueRequired;

  /// No description provided for @placeFormIssueTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text is too long.'**
  String get placeFormIssueTooLong;

  /// No description provided for @placeFormIssueRussianMissing.
  ///
  /// In en, this message translates to:
  /// **'Write the Russian text first.'**
  String get placeFormIssueRussianMissing;

  /// No description provided for @placeFormIssueInvalid.
  ///
  /// In en, this message translates to:
  /// **'This value is not accepted.'**
  String get placeFormIssueInvalid;

  /// No description provided for @placeFormErrorChanged.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this place after you opened it, so nothing was saved. What you typed is still here. Note your changes, open the place again and apply them to the current version.'**
  String get placeFormErrorChanged;

  /// No description provided for @placeFormErrorArchived.
  ///
  /// In en, this message translates to:
  /// **'This place is archived. Restore it to change it.'**
  String get placeFormErrorArchived;

  /// No description provided for @placeFormErrorKindFields.
  ///
  /// In en, this message translates to:
  /// **'A venue needs opening hours and a nature place needs access rules.'**
  String get placeFormErrorKindFields;

  /// No description provided for @placeFormErrorHours.
  ///
  /// In en, this message translates to:
  /// **'The opening hours or the exceptions do not add up.'**
  String get placeFormErrorHours;

  /// No description provided for @placeFormErrorPhoto.
  ///
  /// In en, this message translates to:
  /// **'A photo of this place is not accepted.'**
  String get placeFormErrorPhoto;

  /// No description provided for @placeFormErrorPhotoAlt.
  ///
  /// In en, this message translates to:
  /// **'Every photo needs alt text in Russian, Kazakh and English.'**
  String get placeFormErrorPhotoAlt;

  /// No description provided for @placeFormErrorCatalog.
  ///
  /// In en, this message translates to:
  /// **'A city, district or category is not in the catalog.'**
  String get placeFormErrorCatalog;

  /// No description provided for @placeFormErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some values are not accepted. Review the form and try again.'**
  String get placeFormErrorValidation;

  /// No description provided for @placeFormSectionPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get placeFormSectionPhotos;

  /// No description provided for @placeFormPhotosHelper.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 photos, JPEG, PNG or HEIC, up to 10 MB each. The first photo is the cover. Every photo needs alt text in Russian, Kazakh and English.'**
  String get placeFormPhotosHelper;

  /// No description provided for @placeFormPhotosFull.
  ///
  /// In en, this message translates to:
  /// **'The place has 10 photos. Remove one to add another.'**
  String get placeFormPhotosFull;

  /// No description provided for @placeFormPhotoUploadLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get placeFormPhotoUploadLabel;

  /// No description provided for @placeFormPhotoUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Drop a file here or choose one'**
  String get placeFormPhotoUploadHint;

  /// No description provided for @placeFormPhotoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get placeFormPhotoChoose;

  /// No description provided for @placeFormPhotoRequirements.
  ///
  /// In en, this message translates to:
  /// **'JPEG, PNG or HEIC, up to 10 MB'**
  String get placeFormPhotoRequirements;

  /// No description provided for @placeFormPhotoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading the photo'**
  String get placeFormPhotoUploading;

  /// No description provided for @placeFormPhotoRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get placeFormPhotoRetry;

  /// No description provided for @placeFormPhotoDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get placeFormPhotoDismiss;

  /// No description provided for @placeFormPhotoCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get placeFormPhotoCover;

  /// No description provided for @placeFormPhotoPosition.
  ///
  /// In en, this message translates to:
  /// **'Photo {position} of {count}'**
  String placeFormPhotoPosition(int position, int count);

  /// No description provided for @placeFormPhotoAlt.
  ///
  /// In en, this message translates to:
  /// **'Alt text'**
  String get placeFormPhotoAlt;

  /// No description provided for @placeFormPhotoAltHelper.
  ///
  /// In en, this message translates to:
  /// **'Describe the photo for people who use a screen reader.'**
  String get placeFormPhotoAltHelper;

  /// No description provided for @placeFormPhotoAltMissing.
  ///
  /// In en, this message translates to:
  /// **'Write the alt text in Russian, Kazakh and English.'**
  String get placeFormPhotoAltMissing;

  /// No description provided for @placeFormPhotoMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move photo {position} up'**
  String placeFormPhotoMoveUp(int position);

  /// No description provided for @placeFormPhotoMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move photo {position} down'**
  String placeFormPhotoMoveDown(int position);

  /// No description provided for @placeFormPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo {position}'**
  String placeFormPhotoRemove(int position);

  /// No description provided for @placeFormPhotoDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag photo {position} to change the order'**
  String placeFormPhotoDrag(int position);

  /// No description provided for @placeFormPhotoErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 10 MB.'**
  String get placeFormPhotoErrorTooLarge;

  /// No description provided for @placeFormPhotoErrorFormat.
  ///
  /// In en, this message translates to:
  /// **'Use a JPEG, PNG or HEIC file.'**
  String get placeFormPhotoErrorFormat;

  /// No description provided for @placeFormPhotoErrorUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read as an image.'**
  String get placeFormPhotoErrorUnreadable;

  /// No description provided for @placeFormPhotoErrorMissing.
  ///
  /// In en, this message translates to:
  /// **'The file did not reach the server. Try again.'**
  String get placeFormPhotoErrorMissing;

  /// No description provided for @placeFormPhotoErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The photo storage is unavailable. Try again in a moment.'**
  String get placeFormPhotoErrorUnavailable;
}

class _AdminPlacesLocalizationsDelegate
    extends LocalizationsDelegate<AdminPlacesLocalizations> {
  const _AdminPlacesLocalizationsDelegate();

  @override
  Future<AdminPlacesLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminPlacesLocalizations>(
      lookupAdminPlacesLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminPlacesLocalizationsDelegate old) => false;
}

AdminPlacesLocalizations lookupAdminPlacesLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminPlacesLocalizationsEn();
    case 'kk':
      return AdminPlacesLocalizationsKk();
    case 'ru':
      return AdminPlacesLocalizationsRu();
  }

  throw FlutterError(
    'AdminPlacesLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
