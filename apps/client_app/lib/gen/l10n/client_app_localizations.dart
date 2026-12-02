// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations_en.dart';
import 'client_app_localizations_kk.dart';
import 'client_app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientAppLocalizations
/// returned by `ClientAppLocalizations.of(context)`.
///
/// Applications need to include `ClientAppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientAppLocalizations.localizationsDelegates,
///   supportedLocales: ClientAppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientAppLocalizations.supportedLocales
/// property.
abstract class ClientAppLocalizations {
  ClientAppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientAppLocalizations of(BuildContext context) {
    return Localizations.of<ClientAppLocalizations>(
      context,
      ClientAppLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientAppLocalizations> delegate =
      _ClientAppLocalizationsDelegate();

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

  /// No description provided for @mainNavigationFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get mainNavigationFeed;

  /// No description provided for @mainNavigationMyEvents.
  ///
  /// In en, this message translates to:
  /// **'My events'**
  String get mainNavigationMyEvents;

  /// No description provided for @mainNavigationCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get mainNavigationCreate;

  /// No description provided for @mainNavigationNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get mainNavigationNotifications;

  /// No description provided for @mainNavigationProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get mainNavigationProfile;

  /// No description provided for @myEventsPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your meetups will be here'**
  String get myEventsPlaceholderTitle;

  /// No description provided for @myEventsPlaceholderDescription.
  ///
  /// In en, this message translates to:
  /// **'Meetups you join or host will appear here.'**
  String get myEventsPlaceholderDescription;

  /// No description provided for @notificationsPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsPlaceholderTitle;

  /// No description provided for @notificationsPlaceholderDescription.
  ///
  /// In en, this message translates to:
  /// **'Changes to your meetups and replies to your requests will appear here.'**
  String get notificationsPlaceholderDescription;

  /// No description provided for @registrationWallRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registrationWallRegister;

  /// No description provided for @registrationWallSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get registrationWallSignIn;

  /// No description provided for @myEventsWallTitle.
  ///
  /// In en, this message translates to:
  /// **'Your meetups will be here'**
  String get myEventsWallTitle;

  /// No description provided for @myEventsWallDescription.
  ///
  /// In en, this message translates to:
  /// **'Register and the meetups you join will appear here together with their chats.'**
  String get myEventsWallDescription;

  /// No description provided for @myEventsWallBenefitSignUps.
  ///
  /// In en, this message translates to:
  /// **'Your sign-ups and your meetups'**
  String get myEventsWallBenefitSignUps;

  /// No description provided for @myEventsWallBenefitChats.
  ///
  /// In en, this message translates to:
  /// **'Meetup chats'**
  String get myEventsWallBenefitChats;

  /// No description provided for @myEventsWallBenefitReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders and attendance confirmation'**
  String get myEventsWallBenefitReminders;

  /// No description provided for @notificationsWallTitle.
  ///
  /// In en, this message translates to:
  /// **'Your notifications will be here'**
  String get notificationsWallTitle;

  /// No description provided for @notificationsWallDescription.
  ///
  /// In en, this message translates to:
  /// **'After you register, changes to your meetups and replies to your requests and appeals will arrive here.'**
  String get notificationsWallDescription;

  /// No description provided for @notificationsWallBenefitChanges.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled and cancelled meetups'**
  String get notificationsWallBenefitChanges;

  /// No description provided for @notificationsWallBenefitReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies to requests and appeals'**
  String get notificationsWallBenefitReplies;

  /// No description provided for @notificationsWallBenefitInvitations.
  ///
  /// In en, this message translates to:
  /// **'Meetup invitations'**
  String get notificationsWallBenefitInvitations;

  /// No description provided for @profileWallTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get profileWallTitle;

  /// No description provided for @profileWallDescription.
  ///
  /// In en, this message translates to:
  /// **'With a profile you can join meetups and host your own.'**
  String get profileWallDescription;

  /// No description provided for @profileWallBenefitProfile.
  ///
  /// In en, this message translates to:
  /// **'A profile with a cover and interests'**
  String get profileWallBenefitProfile;

  /// No description provided for @profileWallBenefitEvents.
  ///
  /// In en, this message translates to:
  /// **'Creating your own meetups'**
  String get profileWallBenefitEvents;

  /// No description provided for @profileWallBenefitSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings, consents and data'**
  String get profileWallBenefitSettings;

  /// No description provided for @profilePreferencesNotificationsAndSounds.
  ///
  /// In en, this message translates to:
  /// **'Notifications and sounds'**
  String get profilePreferencesNotificationsAndSounds;

  /// No description provided for @profilePreferencesAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profilePreferencesAppearance;

  /// No description provided for @profilePreferencesLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profilePreferencesLanguage;

  /// No description provided for @profilePreferencesDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get profilePreferencesDevices;

  /// No description provided for @profileSupportFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get profileSupportFaq;

  /// No description provided for @profileSupportSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupportSupport;

  /// No description provided for @appVersionWithBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String appVersionWithBuild(String version, String buildNumber);

  /// No description provided for @appNameValue.
  ///
  /// In en, this message translates to:
  /// **'App: {appName}'**
  String appNameValue(String appName);

  /// No description provided for @appPackageNameValue.
  ///
  /// In en, this message translates to:
  /// **'Package: {packageName}'**
  String appPackageNameValue(String packageName);

  /// No description provided for @appBuildNumberValue.
  ///
  /// In en, this message translates to:
  /// **'Build number: {buildNumber}'**
  String appBuildNumberValue(String buildNumber);

  /// No description provided for @profileAvatarRemoveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove avatar?'**
  String get profileAvatarRemoveDialogTitle;

  /// No description provided for @profileAvatarRemoveDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current avatar will be removed from your profile.'**
  String get profileAvatarRemoveDialogMessage;

  /// No description provided for @profileAvatarActionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove avatar'**
  String get profileAvatarActionRemove;

  /// No description provided for @profileAvatarRemovedSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Avatar removed successfully'**
  String get profileAvatarRemovedSuccessMessage;

  /// No description provided for @profileAvatarUpdatedSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Avatar updated successfully'**
  String get profileAvatarUpdatedSuccessMessage;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @sessionLoadFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your session'**
  String get sessionLoadFailureTitle;

  /// No description provided for @sessionLoadFailureMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get sessionLoadFailureMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue where you left off.'**
  String get sessionExpiredDescription;

  /// No description provided for @sessionExpiredSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get sessionExpiredSignIn;

  /// No description provided for @sessionExpiredNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get sessionExpiredNotNow;

  /// No description provided for @sessionRevokedTitle.
  ///
  /// In en, this message translates to:
  /// **'You were signed out'**
  String get sessionRevokedTitle;

  /// No description provided for @sessionRevokedDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get sessionRevokedDescription;

  /// No description provided for @sessionRevokedOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get sessionRevokedOk;

  /// Title of the dismissible banner shown when a newer app version exists (BRQ-01 S9.2).
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get appUpdateBannerTitle;

  /// Action that opens the app store page to update the app.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appUpdateAction;

  /// Title of the blocking full-screen state shown when the installed version is below the minimum supported one (BRQ-01 S9.3).
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get appUpdateRequiredTitle;

  /// Explanation on the blocking update screen.
  ///
  /// In en, this message translates to:
  /// **'This version of Kezin is no longer supported. Update the app to keep using it.'**
  String get appUpdateRequiredDescription;

  /// Shown on the blocking update screen when the store page could not be opened (BRQ-01 A24); the action then reads Try again.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open the store. Try again, or find Kezin in your app store.'**
  String get appUpdateStoreFailedDescription;

  /// Banner while a maintenance window is near or running, within one day (BRQ-01 S9 step 5, R19). Times are Asia/Almaty.
  ///
  /// In en, this message translates to:
  /// **'Planned maintenance {date} {start}–{end}'**
  String maintenanceBannerTitle(String date, String start, String end);

  /// Banner for a window that crosses midnight; start and end each carry a date and time.
  ///
  /// In en, this message translates to:
  /// **'Planned maintenance {start} – {end}'**
  String maintenanceBannerTitleMultiDay(String start, String end);

  /// Title of the blocking state shown while the service is down inside the window; {end} is a date and time in Asia/Almaty.
  ///
  /// In en, this message translates to:
  /// **'Kezin is under maintenance until {end}'**
  String maintenanceBlockingTitle(String end);

  /// Explanation on the maintenance screen; the action reads Try again.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes are kept. Try again in a moment.'**
  String get maintenanceBlockingDescription;

  /// No description provided for @appealComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Appeals will be available soon'**
  String get appealComingSoon;

  /// Title of the prompt that offers the action a guest started before signing in; the action is a bare noun phrase from the action handler.
  ///
  /// In en, this message translates to:
  /// **'Continue with {action}?'**
  String pendingActionTitle(String action);

  /// Button that runs the offered action after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pendingActionConfirm;

  /// Button that drops the offered action after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pendingActionCancel;

  /// Snackbar shown when the confirmed action failed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again.'**
  String get pendingActionFailed;

  /// Title of the registration wall a guest sees when opening someone else's profile (BRQ-01 S11, AC20).
  ///
  /// In en, this message translates to:
  /// **'Register to open the profile'**
  String get otherProfileWallTitle;

  /// No description provided for @otherProfileWallDescription.
  ///
  /// In en, this message translates to:
  /// **'Profiles are visible only to Kezin members. Registration takes a couple of minutes.'**
  String get otherProfileWallDescription;

  /// No description provided for @otherProfileWallBenefitProfiles.
  ///
  /// In en, this message translates to:
  /// **'Organizer profiles and stats'**
  String get otherProfileWallBenefitProfiles;

  /// No description provided for @otherProfileWallBenefitJoin.
  ///
  /// In en, this message translates to:
  /// **'Joining meetups and the waitlist'**
  String get otherProfileWallBenefitJoin;

  /// No description provided for @otherProfileWallBenefitChats.
  ///
  /// In en, this message translates to:
  /// **'Meetup chats and reminders'**
  String get otherProfileWallBenefitChats;

  /// Title of the registration wall a guest meets when a link opens a request (BRQ-02 S8, A18).
  ///
  /// In en, this message translates to:
  /// **'Register to open your request'**
  String get requestWallTitle;

  /// Description of the registration wall for a request.
  ///
  /// In en, this message translates to:
  /// **'Your requests are visible only to you after you sign in. Registration takes a couple of minutes.'**
  String get requestWallDescription;

  /// Button of a ready data export in My requests (BRQ-02 S8 step 4).
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get requestActionDownload;

  /// Name of the create-event pending action in the sentence "Continue with <action>?" (BRQ-01 A27).
  ///
  /// In en, this message translates to:
  /// **'creating an event'**
  String get pendingActionCreateEvent;

  /// Button of a pending join request in My requests (BRQ-05 S2 step 3, AC15).
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get requestActionCancelRequest;

  /// Name of the open-chat pending action in the sentence "Continue with <action>?" (BRQ-09 AC3).
  ///
  /// In en, this message translates to:
  /// **'opening the chat'**
  String get pendingActionOpenChat;
}

class _ClientAppLocalizationsDelegate
    extends LocalizationsDelegate<ClientAppLocalizations> {
  const _ClientAppLocalizationsDelegate();

  @override
  Future<ClientAppLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientAppLocalizations>(
      lookupClientAppLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientAppLocalizationsDelegate old) => false;
}

ClientAppLocalizations lookupClientAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientAppLocalizationsEn();
    case 'kk':
      return ClientAppLocalizationsKk();
    case 'ru':
      return ClientAppLocalizationsRu();
  }

  throw FlutterError(
    'ClientAppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
