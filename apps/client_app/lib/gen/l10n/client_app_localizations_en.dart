// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAppLocalizationsEn extends ClientAppLocalizations {
  ClientAppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get mainNavigationFeed => 'Feed';

  @override
  String get mainNavigationMyEvents => 'My events';

  @override
  String get mainNavigationCreate => 'Create';

  @override
  String get mainNavigationNotifications => 'Notifications';

  @override
  String get mainNavigationProfile => 'Profile';

  @override
  String get profilePreferencesNotificationsAndSounds =>
      'Notifications and sounds';

  @override
  String get profilePreferencesAppearance => 'Appearance';

  @override
  String get profilePreferencesLanguage => 'Language';

  @override
  String get profilePreferencesDevices => 'Devices';

  @override
  String get profileSupportFaq => 'FAQ';

  @override
  String get profileSupportSupport => 'Support';

  @override
  String appVersionWithBuild(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String appNameValue(String appName) {
    return 'App: $appName';
  }

  @override
  String appPackageNameValue(String packageName) {
    return 'Package: $packageName';
  }

  @override
  String appBuildNumberValue(String buildNumber) {
    return 'Build number: $buildNumber';
  }

  @override
  String get sessionLoadFailureTitle => 'Unable to load your session';

  @override
  String get retry => 'Try again';

  @override
  String get sessionExpiredTitle => 'Your session has expired';

  @override
  String get sessionExpiredDescription =>
      'Sign in again to continue where you left off.';

  @override
  String get sessionExpiredSignIn => 'Sign in';

  @override
  String get sessionExpiredNotNow => 'Not now';

  @override
  String get sessionRevokedTitle => 'You were signed out';

  @override
  String get sessionRevokedDescription => 'Sign in again to continue.';

  @override
  String get sessionRevokedOk => 'OK';

  @override
  String pendingActionTitle(String action) {
    return 'Continue with $action?';
  }

  @override
  String get pendingActionConfirm => 'Continue';

  @override
  String get pendingActionCancel => 'Cancel';

  @override
  String get pendingActionFailed => 'Could not complete the action. Try again.';

  @override
  String get requestActionDownload => 'Download';

  @override
  String get pendingActionCreateEvent => 'creating an event';

  @override
  String get requestActionCancelRequest => 'Cancel request';

  @override
  String get pendingActionOpenChat => 'opening the chat';
}
