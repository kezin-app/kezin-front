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
  /// **'Welcome to Kezin'**
  String get onboardingTitle;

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
