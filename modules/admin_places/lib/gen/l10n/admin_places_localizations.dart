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

  /// No description provided for @placesColumnSubtype.
  ///
  /// In en, this message translates to:
  /// **'Subtype'**
  String get placesColumnSubtype;

  /// No description provided for @placesColumnDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get placesColumnDistrict;

  /// No description provided for @placesColumnState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get placesColumnState;

  /// No description provided for @placesColumnConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Information'**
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
