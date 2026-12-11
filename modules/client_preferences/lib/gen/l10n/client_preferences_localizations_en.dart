// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientPreferencesLocalizationsEn extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationsTitle => 'Notifications and sounds';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageKazakh => 'Kazakh';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageEnglishNative => 'English';

  @override
  String get languageRussianNative => 'Русский';

  @override
  String get languageKazakhNative => 'Қазақша';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsFeedTitle => 'Non-personalized feed';

  @override
  String get settingsFeedDescription =>
      'Show events without using your interests to order them.';

  @override
  String get settingsConsentsTitle => 'Your consents';

  @override
  String get settingsConsentLocationLabel => 'Precise location';

  @override
  String get settingsConsentLocationDescription =>
      'Use my precise location to show events near me.';

  @override
  String get settingsConsentMarketingLabel => 'Marketing messages';

  @override
  String settingsConsentMarketingDescription(int count) {
    return 'Offers and news from Kezin, at most $count a week.';
  }

  @override
  String get settingsLoadingTitle => 'Loading settings';

  @override
  String get settingsOfflineTitle => 'No connection';

  @override
  String get settingsErrorTitle => 'Could not load settings';

  @override
  String get settingsRetry => 'Try again';

  @override
  String get settingsLoadingDescription => 'Just a moment.';

  @override
  String get settingsConsentPersonalDataLabel => 'Personal data processing';

  @override
  String get settingsConsentPersonalDataDescription =>
      'Needed to have an account. Withdrawing it deletes your account.';

  @override
  String get settingsWithdrawTitle => 'Withdraw this consent?';

  @override
  String get settingsWithdrawMessage =>
      'Without it Kezin cannot keep your account. Continuing starts the deletion of your account; you will see what happens and confirm before anything is deleted.';

  @override
  String get settingsWithdrawContinue => 'Continue';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get dismiss => 'Cancel';

  @override
  String get settingsDownloadData => 'Download my data';

  @override
  String get settingsReportProblem => 'Report a problem';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsGuestTitle => 'Sign in to open settings';

  @override
  String get settingsGuestDescription => 'Settings belong to your account.';

  @override
  String get settingsGuestAction => 'Sign in';

  @override
  String get settingsConsentMarketingReset =>
      'The text of this consent changed, so it was switched off. Tick it again if you agree with the new text.';

  @override
  String get settingsSignOut => 'Log out';

  @override
  String get settingsSignOutDialogTitle => 'Log out?';

  @override
  String get settingsSignOutDialogMessage =>
      'You will need to sign in again to access your account.';

  @override
  String get settingsCommercial => 'Commercial activity';

  @override
  String get settingsCommercialDescription => 'If you charge for your events';

  @override
  String get settingsDevices => 'Devices';
}
