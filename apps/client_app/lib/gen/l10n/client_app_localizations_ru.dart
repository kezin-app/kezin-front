// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAppLocalizationsRu extends ClientAppLocalizations {
  ClientAppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get mainNavigationFeed => 'Лента';

  @override
  String get mainNavigationMyEvents => 'Мои встречи';

  @override
  String get mainNavigationCreate => 'Создать';

  @override
  String get mainNavigationNotifications => 'Уведомления';

  @override
  String get mainNavigationProfile => 'Профиль';

  @override
  String get profilePreferencesNotificationsAndSounds => 'Уведомления и звуки';

  @override
  String get profilePreferencesAppearance => 'Внешний вид';

  @override
  String get profilePreferencesLanguage => 'Язык';

  @override
  String get profilePreferencesDevices => 'Устройства';

  @override
  String get profileSupportFaq => 'Частые вопросы';

  @override
  String get profileSupportSupport => 'Поддержка';

  @override
  String appVersionWithBuild(String version, String buildNumber) {
    return 'Версия $version ($buildNumber)';
  }

  @override
  String appNameValue(String appName) {
    return 'Приложение: $appName';
  }

  @override
  String appPackageNameValue(String packageName) {
    return 'Пакет: $packageName';
  }

  @override
  String appBuildNumberValue(String buildNumber) {
    return 'Номер сборки: $buildNumber';
  }

  @override
  String get sessionLoadFailureTitle => 'Не удалось загрузить сессию';

  @override
  String get retry => 'Повторить';

  @override
  String get sessionExpiredTitle => 'Сессия истекла';

  @override
  String get sessionExpiredDescription =>
      'Войдите снова, чтобы продолжить с того же места.';

  @override
  String get sessionExpiredSignIn => 'Войти';

  @override
  String get sessionExpiredNotNow => 'Не сейчас';

  @override
  String get sessionRevokedTitle => 'Вы вышли из аккаунта';

  @override
  String get sessionRevokedDescription => 'Войдите снова, чтобы продолжить.';

  @override
  String get sessionRevokedOk => 'Понятно';

  @override
  String pendingActionTitle(String action) {
    return 'Продолжить: $action?';
  }

  @override
  String get pendingActionConfirm => 'Продолжить';

  @override
  String get pendingActionCancel => 'Отмена';

  @override
  String get pendingActionFailed =>
      'Не удалось выполнить действие. Попробуйте ещё раз.';

  @override
  String get requestActionDownload => 'Скачать';

  @override
  String get pendingActionCreateEvent => 'создание встречи';

  @override
  String get requestActionCancelRequest => 'Отменить запрос';

  @override
  String get pendingActionOpenChat => 'открытие чата';
}
