// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations_en.dart';
import 'client_attendance_localizations_kk.dart';
import 'client_attendance_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientAttendanceLocalizations
/// returned by `ClientAttendanceLocalizations.of(context)`.
///
/// Applications need to include `ClientAttendanceLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_attendance_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientAttendanceLocalizations.localizationsDelegates,
///   supportedLocales: ClientAttendanceLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientAttendanceLocalizations.supportedLocales
/// property.
abstract class ClientAttendanceLocalizations {
  ClientAttendanceLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientAttendanceLocalizations of(BuildContext context) {
    return Localizations.of<ClientAttendanceLocalizations>(
      context,
      ClientAttendanceLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientAttendanceLocalizations> delegate =
      _ClientAttendanceLocalizationsDelegate();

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

  /// App bar title of the Organizer's QR screen (BRQ-06 S1).
  ///
  /// In en, this message translates to:
  /// **'Event QR code'**
  String get eventQrTitle;

  /// Hint under the QR code (BRQ-06 S1 step 1).
  ///
  /// In en, this message translates to:
  /// **'Show this code to participants at the meeting point.'**
  String get eventQrHint;

  /// Counter of marked people, the Organizer included (BRQ-06 S1 step 3, R11), never a percent.
  ///
  /// In en, this message translates to:
  /// **'Marked {marked} of {total}'**
  String eventQrMarked(int marked, int total);

  /// The window of the QR code, 1 hour before the start to 2 hours after the end (BRQ-06 R2), in Almaty time.
  ///
  /// In en, this message translates to:
  /// **'The code works from {from} to {to}.'**
  String eventQrWindow(DateTime from, DateTime to);

  /// No description provided for @eventQrNotYetValid.
  ///
  /// In en, this message translates to:
  /// **'The code is not active yet.'**
  String get eventQrNotYetValid;

  /// No description provided for @eventQrExpired.
  ///
  /// In en, this message translates to:
  /// **'The code is no longer active.'**
  String get eventQrExpired;

  /// No description provided for @eventQrLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading the code'**
  String get eventQrLoadingTitle;

  /// No description provided for @eventQrLoadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get eventQrLoadingDescription;

  /// No description provided for @eventQrUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The code is not available'**
  String get eventQrUnavailableTitle;

  /// No description provided for @eventQrUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'A QR code is shown only to the Organizer of a published event that has not been cancelled.'**
  String get eventQrUnavailableDescription;

  /// No description provided for @eventQrOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get eventQrOfflineTitle;

  /// No description provided for @eventQrOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to show the code.'**
  String get eventQrOfflineDescription;

  /// No description provided for @eventQrErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the code'**
  String get eventQrErrorTitle;

  /// No description provided for @eventQrRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventQrRetry;

  /// No description provided for @eventQrBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get eventQrBack;
}

class _ClientAttendanceLocalizationsDelegate
    extends LocalizationsDelegate<ClientAttendanceLocalizations> {
  const _ClientAttendanceLocalizationsDelegate();

  @override
  Future<ClientAttendanceLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientAttendanceLocalizations>(
      lookupClientAttendanceLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientAttendanceLocalizationsDelegate old) => false;
}

ClientAttendanceLocalizations lookupClientAttendanceLocalizations(
  Locale locale,
) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientAttendanceLocalizationsEn();
    case 'kk':
      return ClientAttendanceLocalizationsKk();
    case 'ru':
      return ClientAttendanceLocalizationsRu();
  }

  throw FlutterError(
    'ClientAttendanceLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
