// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_auth_localizations_en.dart';
import 'admin_auth_localizations_kk.dart';
import 'admin_auth_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminAuthLocalizations
/// returned by `AdminAuthLocalizations.of(context)`.
///
/// Applications need to include `AdminAuthLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_auth_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminAuthLocalizations.localizationsDelegates,
///   supportedLocales: AdminAuthLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminAuthLocalizations.supportedLocales
/// property.
abstract class AdminAuthLocalizations {
  AdminAuthLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminAuthLocalizations of(BuildContext context) {
    return Localizations.of<AdminAuthLocalizations>(
      context,
      AdminAuthLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminAuthLocalizations> delegate =
      _AdminAuthLocalizationsDelegate();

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

  /// No description provided for @authTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSubmit;

  /// Sign-in error for a wrong email or a wrong password; it must not say which one was wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authErrorCredentialsInvalid;

  /// Sign-in error after five failed attempts; time is the local end of the lockout (HH:mm).
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Sign-in is locked until {time}.'**
  String authErrorAccountLocked(String time);

  /// Sign-in lockout error when the server gives no end time.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Sign-in is locked for now; try again later.'**
  String get authErrorAccountLockedNoTime;

  /// No description provided for @authErrorAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Contact an administrator.'**
  String get authErrorAccountDisabled;

  /// No description provided for @authErrorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended.'**
  String get authErrorAccountSuspended;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many sign-in attempts. Wait a minute and try again.'**
  String get authErrorRateLimited;

  /// Sign-in error for an unknown error code.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Try again.'**
  String get authErrorGeneric;

  /// No description provided for @passwordSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your password'**
  String get passwordSetupTitle;

  /// No description provided for @passwordSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'You will sign in to the admin with your email and this password.'**
  String get passwordSetupDescription;

  /// No description provided for @passwordSetupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordSetupPasswordLabel;

  /// No description provided for @passwordSetupPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters.'**
  String get passwordSetupPasswordHelper;

  /// No description provided for @passwordSetupConfirmationLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get passwordSetupConfirmationLabel;

  /// No description provided for @passwordSetupSubmit.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get passwordSetupSubmit;

  /// No description provided for @passwordSetupErrorTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters.'**
  String get passwordSetupErrorTooShort;

  /// Password setup error for a password over 72 bytes UTF-8 (bcrypt limit).
  ///
  /// In en, this message translates to:
  /// **'The password is too long. Use fewer characters.'**
  String get passwordSetupErrorTooLong;

  /// No description provided for @passwordSetupErrorMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordSetupErrorMismatch;

  /// Password setup error PASSWORD_TOO_WEAK from the server.
  ///
  /// In en, this message translates to:
  /// **'This password is too easy to guess. Choose another one.'**
  String get passwordSetupErrorTooWeak;

  /// No description provided for @passwordSetupErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not set the password. Try again.'**
  String get passwordSetupErrorGeneric;

  /// No description provided for @passwordSetupLinkInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This link no longer works'**
  String get passwordSetupLinkInvalidTitle;

  /// Full-screen state for a used, expired (72 h) or malformed setup link; the Admin issues a new one.
  ///
  /// In en, this message translates to:
  /// **'The setup link has already been used or is older than 72 hours. Ask the Admin for a new link.'**
  String get passwordSetupLinkInvalidDescription;

  /// No description provided for @passwordSetupGoToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Go to sign-in'**
  String get passwordSetupGoToSignIn;

  /// Snackbar on the sign-in screen after the first password is set.
  ///
  /// In en, this message translates to:
  /// **'Password set. Sign in with your email and the new password.'**
  String get passwordSetupSuccess;

  /// Shown on the sign-in screen after the server ended the session for 30 minutes without activity (BRQ-13 A16). No warning is shown before.
  ///
  /// In en, this message translates to:
  /// **'You were signed out after 30 minutes of inactivity.'**
  String get authSessionEndedIdle;

  /// Shown on the sign-in screen after the server ended the session (signed out everywhere, role changed, account disabled).
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again.'**
  String get authSessionEndedRevoked;
}

class _AdminAuthLocalizationsDelegate
    extends LocalizationsDelegate<AdminAuthLocalizations> {
  const _AdminAuthLocalizationsDelegate();

  @override
  Future<AdminAuthLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminAuthLocalizations>(
      lookupAdminAuthLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminAuthLocalizationsDelegate old) => false;
}

AdminAuthLocalizations lookupAdminAuthLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminAuthLocalizationsEn();
    case 'kk':
      return AdminAuthLocalizationsKk();
    case 'ru':
      return AdminAuthLocalizationsRu();
  }

  throw FlutterError(
    'AdminAuthLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
