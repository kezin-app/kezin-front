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
}
