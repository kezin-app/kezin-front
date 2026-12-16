// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations_en.dart';
import 'admin_app_localizations_kk.dart';
import 'admin_app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminAppLocalizations
/// returned by `AdminAppLocalizations.of(context)`.
///
/// Applications need to include `AdminAppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminAppLocalizations.localizationsDelegates,
///   supportedLocales: AdminAppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminAppLocalizations.supportedLocales
/// property.
abstract class AdminAppLocalizations {
  AdminAppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminAppLocalizations of(BuildContext context) {
    return Localizations.of<AdminAppLocalizations>(
      context,
      AdminAppLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminAppLocalizations> delegate =
      _AdminAppLocalizationsDelegate();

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

  /// No description provided for @adminAppTitle.
  ///
  /// In en, this message translates to:
  /// **'{appName} Admin'**
  String adminAppTitle(String appName);

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutTitle;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use the admin.'**
  String get logoutMessage;

  /// No description provided for @unsavedDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get unsavedDiscardTitle;

  /// No description provided for @unsavedDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you entered has not been saved and will be lost.'**
  String get unsavedDiscardMessage;

  /// No description provided for @unsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get unsavedDiscard;

  /// No description provided for @unsavedKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get unsavedKeepEditing;

  /// No description provided for @unsavedSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave unsaved changes?'**
  String get unsavedSwitchTitle;

  /// No description provided for @unsavedSwitchMessage.
  ///
  /// In en, this message translates to:
  /// **'What you entered is not saved. It stays in its section while the app is open; reloading or signing out loses it.'**
  String get unsavedSwitchMessage;

  /// No description provided for @unsavedSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch section'**
  String get unsavedSwitch;

  /// No description provided for @logoutUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes and signing out discards them.'**
  String get logoutUnsavedMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @sessionLoadFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the admin session'**
  String get sessionLoadFailureTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Label of the sidebar account row when the user has no e-mail.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Accessible name of the admin sidebar navigation.
  ///
  /// In en, this message translates to:
  /// **'Admin sections'**
  String get adminNavigation;

  /// Title of the full-screen state shown when the admin window is narrower than the desktop minimum.
  ///
  /// In en, this message translates to:
  /// **'Use a desktop browser'**
  String get desktopGateTitle;

  /// Description of the desktop gate state.
  ///
  /// In en, this message translates to:
  /// **'The admin panel works in a window at least {minWidth} px wide. Open it on a computer or widen the browser window.'**
  String desktopGateDescription(int minWidth);

  /// Accessible label of the desktop gate state.
  ///
  /// In en, this message translates to:
  /// **'The admin panel is available only in a desktop browser'**
  String get desktopGateSemanticsLabel;

  /// Sidebar label of the moderation section (queue and cases).
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get sectionModeration;

  /// Sidebar label of the users section.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get sectionUsers;

  /// Sidebar label of the events and attendance section.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get sectionEvents;

  /// Sidebar label of the place catalog section.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get sectionPlaces;

  /// Sidebar label of the metrics section.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get sectionMetrics;

  /// Sidebar label of the section with logs, legal documents and app configuration.
  ///
  /// In en, this message translates to:
  /// **'Compliance'**
  String get sectionCompliance;

  /// Name of the super admin staff role (BRQ-13 R11).
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get roleSuperAdmin;

  /// Name of the admin staff role.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// Name of the moderator staff role.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get roleModerator;

  /// Name of the support staff role.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get roleSupport;

  /// Title of the admin home state.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the admin panel'**
  String get homeEmptyTitle;

  /// Description of the admin home state.
  ///
  /// In en, this message translates to:
  /// **'Choose a section in the sidebar.'**
  String get homeEmptyDescription;

  /// Title of the state for an admin address that matches no section.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFoundTitle;

  /// Description of the page-not-found state.
  ///
  /// In en, this message translates to:
  /// **'Choose a section in the sidebar.'**
  String get pageNotFoundDescription;

  /// Accessible label of the count badge on a sidebar item.
  ///
  /// In en, this message translates to:
  /// **'New: {count}'**
  String sidebarBadgeLabel(int count);

  /// Accessible name of the sidebar account row that opens the account menu.
  ///
  /// In en, this message translates to:
  /// **'Account menu'**
  String get accountMenuSemanticLabel;
}

class _AdminAppLocalizationsDelegate
    extends LocalizationsDelegate<AdminAppLocalizations> {
  const _AdminAppLocalizationsDelegate();

  @override
  Future<AdminAppLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminAppLocalizations>(
      lookupAdminAppLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminAppLocalizationsDelegate old) => false;
}

AdminAppLocalizations lookupAdminAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminAppLocalizationsEn();
    case 'kk':
      return AdminAppLocalizationsKk();
    case 'ru':
      return AdminAppLocalizationsRu();
  }

  throw FlutterError(
    'AdminAppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
