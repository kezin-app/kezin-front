// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientProfileLocalizationsRu extends ClientProfileLocalizations {
  ClientProfileLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get logout => 'Выйти';

  @override
  String get dismiss => 'Закрыть';

  @override
  String get profileAvatarActionChange => 'Изменить аватар';

  @override
  String get profileAvatarActionRemove => 'Удалить аватар';

  @override
  String get profileAvatarActionView => 'Посмотреть аватар';

  @override
  String get profileAvatarActions => 'Действия с аватаром';

  @override
  String get profileEditFullNameLabel => 'Полное имя';

  @override
  String get profileEditDiscardChanges => 'Выйти без сохранения';

  @override
  String get profileEditDiscardChangesMessage =>
      'Изменения профиля ещё не сохранены.';

  @override
  String get profileEditDiscardChangesTitle => 'Выйти без сохранения?';

  @override
  String get profileEditInvalidOtpMessage =>
      'Код не подошёл. Проверьте его и попробуйте ещё раз.';

  @override
  String get profileEditLogout => 'Выйти';

  @override
  String get profileEditLogoutDialogMessage =>
      'Чтобы снова получить доступ к аккаунту, потребуется войти.';

  @override
  String get profileEditLogoutDialogTitle => 'Выйти?';

  @override
  String profileEditOtpBottomSheetDescription(String phoneNumber) {
    return 'Мы отправили 6-значный код на номер $phoneNumber. Введите его, чтобы подтвердить номер.';
  }

  @override
  String get profileEditOtpBottomSheetTitle => 'Введите код подтверждения';

  @override
  String get profileEditPhoneNumberLabel => 'Номер телефона';

  @override
  String get profileEditPhoneNumberInvalidFormatMessage =>
      'Введите 10 цифр номера телефона.';

  @override
  String get profileEditPhoneVerificationPrompt =>
      'Номер телефона не подтверждён';

  @override
  String profileEditPhoneVerificationRequestMessage(String phoneNumber) {
    return 'Отправить код на $phoneNumber?';
  }

  @override
  String get profileEditPhoneVerificationRequestTitle =>
      'Подтвердить номер телефона';

  @override
  String get profileEditPhoneVerificationSendCode => 'Отправить';

  @override
  String get profileEditPhoneVerified => 'Подтверждён';

  @override
  String get profileEditRemoveAccount => 'Удалить аккаунт';

  @override
  String get profileEditRemoveAccountDialogMessage =>
      'Будет отправлен запрос на удаление аккаунта, после чего вы выйдете.';

  @override
  String get profileEditRemoveAccountDialogTitle => 'Удалить аккаунт?';

  @override
  String get profileEditSaveChanges => 'Сохранить изменения';

  @override
  String get profileEditTitle => 'Редактировать профиль';

  @override
  String get profileEditVerifyNow => 'Подтвердить';

  @override
  String get profileSavedSuccessMessage => 'Профиль успешно сохранён';

  @override
  String get revokeAllSessions => 'Отозвать всё';

  @override
  String get revokeAllSessionsDialogMessage =>
      'Потребуется повторный вход на всех устройствах.';

  @override
  String get revokeAllSessionsDialogTitle => 'Отозвать все сеансы?';

  @override
  String get revokeSession => 'Отозвать';

  @override
  String get revokeSessionDialogMessage =>
      'На этом устройстве потребуется войти снова.';

  @override
  String get revokeSessionDialogTitle => 'Отозвать этот сеанс?';

  @override
  String get sessionsListEmptyTitle => 'Сеансов пока нет';

  @override
  String get sessionsRetry => 'Повторить';

  @override
  String sessionsSessionLastActive(String formatted) {
    return 'Последняя активность: $formatted';
  }

  @override
  String get sessionsTitle => 'Сеансы';

  @override
  String get accountRestrictedSuspendedTitle => 'Ваш аккаунт приостановлен';

  @override
  String get accountRestrictedBannedTitle => 'Ваш аккаунт заблокирован';

  @override
  String get accountRestrictedGenericReason =>
      'Модератор ограничил ваш аккаунт.';

  @override
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Приостановлен до $dateString';
  }

  @override
  String get accountRestrictedCheckAgain => 'Проверить снова';

  @override
  String get accountRestrictedAppeal => 'Обжаловать';

  @override
  String get accountRestrictedSignOut => 'Выйти';

  @override
  String get accountRestrictedAppealUnavailable => 'Обжалование скоро появится';

  @override
  String get userDeletionRequestedTitle => 'Аккаунт ожидает удаления';

  @override
  String get userDeletionRequestedMessage =>
      'Этот аккаунт поставлен на удаление, поэтому войти в него нельзя.';

  @override
  String userDeletionRequestedDueOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Он будет удалён $dateString.';
  }

  @override
  String get userDeletionBackToApp => 'Вернуться в приложение';

  @override
  String get userDeletionSignOut => 'Выйти';

  @override
  String get userDeletedTitle => 'Ваш аккаунт удалён';

  @override
  String get userDeletedMessage =>
      'Этот аккаунт был окончательно удалён. Чтобы продолжить, войдите в другой аккаунт.';
}
