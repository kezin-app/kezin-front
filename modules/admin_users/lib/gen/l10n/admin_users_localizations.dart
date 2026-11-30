// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations_en.dart';
import 'admin_users_localizations_kk.dart';
import 'admin_users_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminUsersLocalizations
/// returned by `AdminUsersLocalizations.of(context)`.
///
/// Applications need to include `AdminUsersLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_users_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminUsersLocalizations.localizationsDelegates,
///   supportedLocales: AdminUsersLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminUsersLocalizations.supportedLocales
/// property.
abstract class AdminUsersLocalizations {
  AdminUsersLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminUsersLocalizations of(BuildContext context) {
    return Localizations.of<AdminUsersLocalizations>(
      context,
      AdminUsersLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminUsersLocalizations> delegate =
      _AdminUsersLocalizationsDelegate();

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

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersTitle;

  /// No description provided for @usersRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get usersRefresh;

  /// No description provided for @usersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Phone, display name, user ID or event ID'**
  String get usersSearchHint;

  /// No description provided for @usersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get usersSearch;

  /// No description provided for @usersSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'A search by phone is recorded in the access log with the masked number.'**
  String get usersSearchHelp;

  /// No description provided for @usersSearchByLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by'**
  String get usersSearchByLabel;

  /// No description provided for @usersSearchByAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get usersSearchByAuto;

  /// No description provided for @usersSearchByPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get usersSearchByPhone;

  /// No description provided for @usersSearchByDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get usersSearchByDisplayName;

  /// No description provided for @usersSearchByUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get usersSearchByUserId;

  /// No description provided for @usersSearchByEventId.
  ///
  /// In en, this message translates to:
  /// **'Event ID'**
  String get usersSearchByEventId;

  /// No description provided for @usersFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get usersFilters;

  /// No description provided for @usersFiltersWithCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String usersFiltersWithCount(int count);

  /// No description provided for @usersFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the list of users'**
  String get usersFiltersSubtitle;

  /// No description provided for @usersFiltersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get usersFiltersReset;

  /// No description provided for @usersFiltersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get usersFiltersApply;

  /// No description provided for @usersFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'User status'**
  String get usersFilterStatus;

  /// No description provided for @usersFilterStatusAll.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get usersFilterStatusAll;

  /// No description provided for @usersFilterStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get usersFilterStatusActive;

  /// No description provided for @usersFilterStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get usersFilterStatusBlocked;

  /// No description provided for @usersColumnName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get usersColumnName;

  /// No description provided for @usersColumnPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get usersColumnPhone;

  /// No description provided for @usersColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get usersColumnStatus;

  /// No description provided for @usersColumnRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get usersColumnRegistered;

  /// No description provided for @usersErasedName.
  ///
  /// In en, this message translates to:
  /// **'Erased account'**
  String get usersErasedName;

  /// No description provided for @usersNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone'**
  String get usersNoPhone;

  /// No description provided for @usersPhoneMasked.
  ///
  /// In en, this message translates to:
  /// **'•••• {last4}'**
  String usersPhoneMasked(String last4);

  /// No description provided for @usersStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get usersStatusActive;

  /// No description provided for @usersStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get usersStatusSuspended;

  /// No description provided for @usersStatusBanned.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get usersStatusBanned;

  /// No description provided for @usersStatusDeletionRequested.
  ///
  /// In en, this message translates to:
  /// **'Deletion requested'**
  String get usersStatusDeletionRequested;

  /// No description provided for @usersStatusDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get usersStatusDeleted;

  /// No description provided for @usersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get usersEmptyTitle;

  /// No description provided for @usersEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'There are no accounts yet.'**
  String get usersEmptyDescription;

  /// No description provided for @usersEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this search or filter. Check the text and the search type.'**
  String get usersEmptyFilteredDescription;

  /// No description provided for @usersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The users could not be loaded'**
  String get usersErrorTitle;

  /// No description provided for @usersErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get usersErrorDescription;

  /// No description provided for @usersOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get usersOfflineTitle;

  /// No description provided for @usersOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get usersOfflineDescription;

  /// No description provided for @usersSearchRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'This search cannot be run'**
  String get usersSearchRefusedTitle;

  /// No description provided for @usersErrorSearchInvalid.
  ///
  /// In en, this message translates to:
  /// **'The search text does not fit the search type: a phone is written with the country code (+7…), an ID is a UUID, and the text is up to 100 characters.'**
  String get usersErrorSearchInvalid;

  /// No description provided for @usersRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get usersRetry;

  /// No description provided for @usersOpenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The profile is not available yet.'**
  String get usersOpenUnavailable;

  /// No description provided for @usersPagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String usersPagination(int page, int total);
}

class _AdminUsersLocalizationsDelegate
    extends LocalizationsDelegate<AdminUsersLocalizations> {
  const _AdminUsersLocalizationsDelegate();

  @override
  Future<AdminUsersLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminUsersLocalizations>(
      lookupAdminUsersLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminUsersLocalizationsDelegate old) => false;
}

AdminUsersLocalizations lookupAdminUsersLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminUsersLocalizationsEn();
    case 'kk':
      return AdminUsersLocalizationsKk();
    case 'ru':
      return AdminUsersLocalizationsRu();
  }

  throw FlutterError(
    'AdminUsersLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
