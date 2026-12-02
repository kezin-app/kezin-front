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
  String get myEventsPlaceholderTitle => 'Your meetups will be here';

  @override
  String get myEventsPlaceholderDescription =>
      'Meetups you join or host will appear here.';

  @override
  String get notificationsPlaceholderTitle => 'No notifications yet';

  @override
  String get notificationsPlaceholderDescription =>
      'Changes to your meetups and replies to your requests will appear here.';

  @override
  String get registrationWallRegister => 'Register';

  @override
  String get registrationWallSignIn => 'Already have an account? Sign in';

  @override
  String get myEventsWallTitle => 'Your meetups will be here';

  @override
  String get myEventsWallDescription =>
      'Register and the meetups you join will appear here together with their chats.';

  @override
  String get myEventsWallBenefitSignUps => 'Your sign-ups and your meetups';

  @override
  String get myEventsWallBenefitChats => 'Meetup chats';

  @override
  String get myEventsWallBenefitReminders =>
      'Reminders and attendance confirmation';

  @override
  String get notificationsWallTitle => 'Your notifications will be here';

  @override
  String get notificationsWallDescription =>
      'After you register, changes to your meetups and replies to your requests and appeals will arrive here.';

  @override
  String get notificationsWallBenefitChanges =>
      'Rescheduled and cancelled meetups';

  @override
  String get notificationsWallBenefitReplies =>
      'Replies to requests and appeals';

  @override
  String get notificationsWallBenefitInvitations => 'Meetup invitations';

  @override
  String get profileWallTitle => 'Create your profile';

  @override
  String get profileWallDescription =>
      'With a profile you can join meetups and host your own.';

  @override
  String get profileWallBenefitProfile =>
      'A profile with a cover and interests';

  @override
  String get profileWallBenefitEvents => 'Creating your own meetups';

  @override
  String get profileWallBenefitSettings => 'Settings, consents and data';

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
  String get profileAvatarRemoveDialogTitle => 'Remove avatar?';

  @override
  String get profileAvatarRemoveDialogMessage =>
      'Your current avatar will be removed from your profile.';

  @override
  String get profileAvatarActionRemove => 'Remove avatar';

  @override
  String get profileAvatarRemovedSuccessMessage =>
      'Avatar removed successfully';

  @override
  String get profileAvatarUpdatedSuccessMessage =>
      'Avatar updated successfully';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get sessionLoadFailureTitle => 'Unable to load your session';

  @override
  String get sessionLoadFailureMessage =>
      'Check your connection and try again.';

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
  String get appUpdateBannerTitle => 'A new version is available';

  @override
  String get appUpdateAction => 'Update';

  @override
  String get appUpdateRequiredTitle => 'Update the app';

  @override
  String get appUpdateRequiredDescription =>
      'This version of Kezin is no longer supported. Update the app to keep using it.';

  @override
  String get appUpdateStoreFailedDescription =>
      'We couldn\'t open the store. Try again, or find Kezin in your app store.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Planned maintenance $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Planned maintenance $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'Kezin is under maintenance until $end';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Your unsaved changes are kept. Try again in a moment.';

  @override
  String get appealComingSoon => 'Appeals will be available soon';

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
  String get otherProfileWallTitle => 'Register to open the profile';

  @override
  String get otherProfileWallDescription =>
      'Profiles are visible only to Kezin members. Registration takes a couple of minutes.';

  @override
  String get otherProfileWallBenefitProfiles => 'Organizer profiles and stats';

  @override
  String get otherProfileWallBenefitJoin => 'Joining meetups and the waitlist';

  @override
  String get otherProfileWallBenefitChats => 'Meetup chats and reminders';

  @override
  String get requestWallTitle => 'Register to open your request';

  @override
  String get requestWallDescription =>
      'Your requests are visible only to you after you sign in. Registration takes a couple of minutes.';

  @override
  String get requestActionDownload => 'Download';

  @override
  String get pendingActionCreateEvent => 'creating an event';

  @override
  String get requestActionCancelRequest => 'Cancel request';

  @override
  String get pendingActionOpenChat => 'opening the chat';
}
