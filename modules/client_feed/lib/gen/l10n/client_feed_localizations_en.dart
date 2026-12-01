// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientFeedLocalizationsEn extends ClientFeedLocalizations {
  ClientFeedLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get onboardingTitle => 'Welcome to Kezin';

  @override
  String get onboardingDescription =>
      'Pick your city and what you like, and the feed will fit you. You can skip this. Your choices stay on this phone and no account is needed.';

  @override
  String get onboardingCityLabel => 'City';

  @override
  String get onboardingInterestsTitle => 'Interests';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingRetry => 'Try again';

  @override
  String get onboardingLoadingTitle => 'Loading';

  @override
  String get onboardingOfflineTitle => 'No connection';

  @override
  String get onboardingErrorTitle => 'Could not load the options';

  @override
  String get onboardingLoadingDescription => 'Just a moment.';

  @override
  String get nearYouExplanationTitle => 'Show events near you?';

  @override
  String get nearYouExplanationBody =>
      'Kezin uses your approximate location only to put events closest to you first. It stays on your phone and is not stored.';

  @override
  String get nearYouExplanationAllow => 'Allow';

  @override
  String get nearYouExplanationNotNow => 'Not now';

  @override
  String get districtPickerTitle => 'Choose a district';

  @override
  String get districtPickerDescription =>
      'Events in this district come first in your feed.';

  @override
  String get districtPickerLoading => 'Loading districts';

  @override
  String get districtPickerRetry => 'Try again';

  @override
  String get districtPickerOfflineTitle => 'No connection';

  @override
  String get districtPickerErrorTitle => 'Could not load districts';

  @override
  String get districtPickerEmptyTitle => 'No districts yet';

  @override
  String get districtPickerEmptyDescription =>
      'The feed shows events of the whole city.';

  @override
  String get nearYouSettingsTitle => 'Location is off for Kezin';

  @override
  String get nearYouSettingsMessage =>
      'Your chosen district is used. To use your location, turn it on in the settings.';

  @override
  String get nearYouSettingsOpen => 'Open settings';
}
