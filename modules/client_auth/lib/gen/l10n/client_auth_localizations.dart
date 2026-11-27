// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations_en.dart';
import 'client_auth_localizations_kk.dart';
import 'client_auth_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientAuthLocalizations
/// returned by `ClientAuthLocalizations.of(context)`.
///
/// Applications need to include `ClientAuthLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_auth_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientAuthLocalizations.localizationsDelegates,
///   supportedLocales: ClientAuthLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientAuthLocalizations.supportedLocales
/// property.
abstract class ClientAuthLocalizations {
  ClientAuthLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientAuthLocalizations of(BuildContext context) {
    return Localizations.of<ClientAuthLocalizations>(
      context,
      ClientAuthLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientAuthLocalizations> delegate =
      _ClientAuthLocalizationsDelegate();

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

  /// App bar title of the phone sign-in screen (BRQ-01 S3).
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authTitle;

  /// No description provided for @authPhoneHeadline.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get authPhoneHeadline;

  /// No description provided for @authPhoneDescription.
  ///
  /// In en, this message translates to:
  /// **'We will send you a 6-digit code by SMS.'**
  String get authPhoneDescription;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneLabel;

  /// Placeholder of the national number in the phone field; digits only, the same in every language.
  ///
  /// In en, this message translates to:
  /// **'777 000 00 00'**
  String get authPhonePlaceholder;

  /// Inline error of an incomplete or invalid number (BRQ-01 A7).
  ///
  /// In en, this message translates to:
  /// **'Enter the full phone number'**
  String get authPhoneInvalid;

  /// Title of the sheet that picks the country of the phone number.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get authCountryTitle;

  /// No description provided for @authGetCode.
  ///
  /// In en, this message translates to:
  /// **'Get code'**
  String get authGetCode;

  /// No description provided for @authCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get authCodeTitle;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}'**
  String authCodeSentTo(String phone);

  /// Label and screen-reader name of the 6-digit code input.
  ///
  /// In en, this message translates to:
  /// **'Code from the SMS'**
  String get authCodeLabel;

  /// No description provided for @authCodeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authCodeSubmit;

  /// Inline error of a wrong code with the attempts left (BRQ-01 A8).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Wrong code. No attempts left.} =1{Wrong code. 1 attempt left.} other{Wrong code. {count} attempts left.}}'**
  String authCodeWrong(int count);

  /// No description provided for @authCodeWrongNoCount.
  ///
  /// In en, this message translates to:
  /// **'Wrong code.'**
  String get authCodeWrongNoCount;

  /// The code is no longer valid (BRQ-01 A9).
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Request a new one.'**
  String get authCodeExpired;

  /// The third wrong code invalidated it (BRQ-01 A8).
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Request a new code.'**
  String get authCodeInvalidated;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Send the code again'**
  String get authResend;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {time}'**
  String authResendIn(String time);

  /// The SMS provider failed (BRQ-01 A10).
  ///
  /// In en, this message translates to:
  /// **'We could not send the code. Try again later.'**
  String get authDeliveryFailed;

  /// No description provided for @authLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts'**
  String get authLimitTitle;

  /// No description provided for @authLimitNumberMessage.
  ///
  /// In en, this message translates to:
  /// **'This number has reached the limit of codes. You can request a new code at {time}.'**
  String authLimitNumberMessage(String time);

  /// No description provided for @authLimitDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'This device has requested too many codes. You can request a new code at {time}.'**
  String authLimitDeviceMessage(String time);

  /// No description provided for @authLimitTooEarlyMessage.
  ///
  /// In en, this message translates to:
  /// **'A new code can be requested at {time}.'**
  String authLimitTooEarlyMessage(String time);

  /// No description provided for @authLimitTimer.
  ///
  /// In en, this message translates to:
  /// **'Retry in {time}'**
  String authLimitTimer(String time);

  /// No description provided for @authLimitReady.
  ///
  /// In en, this message translates to:
  /// **'You can request a new code'**
  String get authLimitReady;

  /// No description provided for @authLimitRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get authLimitRetry;

  /// No description provided for @authLimitBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the phone number'**
  String get authLimitBack;

  /// No description provided for @authRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration is coming next'**
  String get authRegistrationTitle;

  /// No description provided for @authRegistrationDescription.
  ///
  /// In en, this message translates to:
  /// **'This number has no Kezin account yet. Creating an account will be added in the next version of the app.'**
  String get authRegistrationDescription;

  /// No description provided for @authRegistrationBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the app'**
  String get authRegistrationBack;
}

class _ClientAuthLocalizationsDelegate
    extends LocalizationsDelegate<ClientAuthLocalizations> {
  const _ClientAuthLocalizationsDelegate();

  @override
  Future<ClientAuthLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientAuthLocalizations>(
      lookupClientAuthLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientAuthLocalizationsDelegate old) => false;
}

ClientAuthLocalizations lookupClientAuthLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientAuthLocalizationsEn();
    case 'kk':
      return ClientAuthLocalizationsKk();
    case 'ru':
      return ClientAuthLocalizationsRu();
  }

  throw FlutterError(
    'ClientAuthLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
