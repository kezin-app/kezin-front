// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientFeedLocalizationsRu extends ClientFeedLocalizations {
  ClientFeedLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get onboardingTitle => 'Добро пожаловать в Kezin';

  @override
  String get onboardingDescription =>
      'Выберите город и то, что вам нравится, и лента подстроится. Это можно пропустить. Выбор остаётся на этом телефоне, аккаунт не нужен.';

  @override
  String get onboardingCityLabel => 'Город';

  @override
  String get onboardingInterestsTitle => 'Интересы';

  @override
  String get onboardingContinue => 'Продолжить';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingRetry => 'Повторить';

  @override
  String get onboardingLoadingTitle => 'Загрузка';

  @override
  String get onboardingOfflineTitle => 'Нет подключения';

  @override
  String get onboardingErrorTitle => 'Не удалось загрузить варианты';

  @override
  String get onboardingLoadingDescription => 'Минуту.';
}
