// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DesignSystemLocalizationsEn extends DesignSystemLocalizations {
  DesignSystemLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Sign in with Apple';

  @override
  String get appleButtonSignUp => 'Sign up with Apple';

  @override
  String get appleButtonContinue => 'Continue with Apple';

  @override
  String get googleButtonSignIn => 'Sign in with Google';

  @override
  String get googleButtonSignUp => 'Sign up with Google';

  @override
  String get googleButtonContinue => 'Continue with Google';

  @override
  String get actionLoading => 'Loading';

  @override
  String get fieldClear => 'Clear';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get numberIncrease => 'Increase';

  @override
  String get numberDecrease => 'Decrease';

  @override
  String get phoneCountryCode => 'Country code';

  @override
  String get countryKazakhstan => 'Kazakhstan';

  @override
  String get countryRussia => 'Russia';

  @override
  String get countryUnitedStates => 'United States';

  @override
  String get countryUnitedKingdom => 'United Kingdom';

  @override
  String fieldCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchRemoveRecent => 'Remove from history';

  @override
  String chipRemove(String label) {
    return 'Remove $label';
  }

  @override
  String galleryCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get galleryPrevious => 'Previous image';

  @override
  String get galleryNext => 'Next image';

  @override
  String get imageEmpty => 'No image';

  @override
  String get imageError => 'Couldn\'t load image';

  @override
  String get feedbackClose => 'Close';
}
