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
  String get myEventsPlaceholderTitle => 'Здесь будут ваши встречи';

  @override
  String get myEventsPlaceholderDescription =>
      'Встречи, на которые вы записались, и ваши встречи появятся здесь.';

  @override
  String get notificationsPlaceholderTitle => 'Уведомлений пока нет';

  @override
  String get notificationsPlaceholderDescription =>
      'Сюда придут изменения ваших встреч и ответы на заявки.';

  @override
  String get registrationWallRegister => 'Зарегистрироваться';

  @override
  String get registrationWallSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get myEventsWallTitle => 'Здесь будут ваши встречи';

  @override
  String get myEventsWallDescription =>
      'Зарегистрируйтесь — и встречи, на которые вы записались, появятся здесь вместе с их чатами.';

  @override
  String get myEventsWallBenefitSignUps => 'Ваши записи и ваши встречи';

  @override
  String get myEventsWallBenefitChats => 'Чаты встреч';

  @override
  String get myEventsWallBenefitReminders =>
      'Напоминания и подтверждение участия';

  @override
  String get notificationsWallTitle => 'Здесь будут уведомления';

  @override
  String get notificationsWallDescription =>
      'После регистрации сюда придут изменения ваших встреч, ответы на заявки и обращения.';

  @override
  String get notificationsWallBenefitChanges => 'Перенос и отмена ваших встреч';

  @override
  String get notificationsWallBenefitReplies => 'Ответы на заявки и обращения';

  @override
  String get notificationsWallBenefitInvitations => 'Приглашения на встречи';

  @override
  String get profileWallTitle => 'Создайте свой профиль';

  @override
  String get profileWallDescription =>
      'С профилем можно записываться на встречи и проводить свои.';

  @override
  String get profileWallBenefitProfile => 'Профиль с обложкой и интересами';

  @override
  String get profileWallBenefitEvents => 'Создание своих встреч';

  @override
  String get profileWallBenefitSettings => 'Настройки, согласия и данные';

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
  String get profileAvatarRemoveDialogTitle => 'Удалить аватар?';

  @override
  String get profileAvatarRemoveDialogMessage =>
      'Текущий аватар будет удалён из вашего профиля.';

  @override
  String get profileAvatarActionRemove => 'Удалить аватар';

  @override
  String get profileAvatarRemovedSuccessMessage => 'Аватар успешно удалён';

  @override
  String get profileAvatarUpdatedSuccessMessage => 'Аватар успешно обновлён';

  @override
  String get dismiss => 'Закрыть';

  @override
  String get sessionLoadFailureTitle => 'Не удалось загрузить сессию';

  @override
  String get sessionLoadFailureMessage =>
      'Проверьте подключение и повторите попытку.';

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
  String get appUpdateBannerTitle => 'Доступна новая версия';

  @override
  String get appUpdateAction => 'Обновить';

  @override
  String get appUpdateRequiredTitle => 'Обновите приложение';

  @override
  String get appUpdateRequiredDescription =>
      'Эта версия Kezin больше не поддерживается. Обновите приложение, чтобы продолжить.';

  @override
  String get appUpdateStoreFailedDescription =>
      'Не удалось открыть магазин приложений. Повторите попытку или найдите Kezin в магазине вручную.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Плановые работы $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Плановые работы $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'Kezin на техническом обслуживании до $end';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Несохранённые изменения не потеряются. Повторите попытку чуть позже.';

  @override
  String get appealComingSoon => 'Обжалование скоро появится';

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
  String get otherProfileWallTitle =>
      'Зарегистрируйтесь, чтобы открыть профиль';

  @override
  String get otherProfileWallDescription =>
      'Профили людей видны только участникам Kezin. Регистрация займёт пару минут.';

  @override
  String get otherProfileWallBenefitProfiles =>
      'Профили и статистика организаторов';

  @override
  String get otherProfileWallBenefitJoin => 'Запись на встречи и лист ожидания';

  @override
  String get otherProfileWallBenefitChats => 'Чаты встреч и напоминания';

  @override
  String get requestWallTitle => 'Зарегистрируйтесь, чтобы открыть запрос';

  @override
  String get requestWallDescription =>
      'Ваши запросы видны только вам после входа. Регистрация занимает пару минут.';

  @override
  String get requestActionDownload => 'Скачать';

  @override
  String get pendingActionCreateEvent => 'создание встречи';

  @override
  String get requestActionCancelRequest => 'Отменить запрос';

  @override
  String get pendingActionOpenChat => 'открытие чата';
}
