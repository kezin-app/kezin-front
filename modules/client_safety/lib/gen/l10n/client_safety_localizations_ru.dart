// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_safety_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientSafetyLocalizationsRu extends ClientSafetyLocalizations {
  ClientSafetyLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get reportFormTitle => 'Пожаловаться';

  @override
  String get reportFormReasonsTitle => 'Что произошло?';

  @override
  String reportFormSubjectEvent(String name) {
    return 'Встреча: $name';
  }

  @override
  String reportFormSubjectUser(String name) {
    return 'Человек: $name';
  }

  @override
  String get reportFormSubjectPlatform => 'Kezin';

  @override
  String get reportFormCommentLabel => 'Комментарий';

  @override
  String get reportFormCommentHelper =>
      'Опишите, что произошло: от 20 до 1000 символов.';

  @override
  String get reportFormCommentTooShort => 'Напишите не меньше 20 символов.';

  @override
  String get reportFormScreenshots => 'Добавить скриншоты, до 3';

  @override
  String reportFormScreenshotRemove(int index) {
    return 'Удалить скриншот $index';
  }

  @override
  String get reportFormOffline => 'Это случилось на встрече офлайн';

  @override
  String get reportFormOfflineDate => 'Дата встречи';

  @override
  String get reportFormOfflineDateConfirm => 'Выбрать';

  @override
  String get reportFormContact => 'Kezin может связаться со мной';

  @override
  String get reportFormNoteDefault =>
      'Не добавляйте лишние персональные данные.';

  @override
  String get reportFormNoteOffline =>
      'Если это случилось на встрече офлайн, другой человек может догадаться, кто пожаловался.';

  @override
  String get reportFormEmergencyTitle =>
      'Если вам угрожает опасность сейчас, звоните 112.';

  @override
  String get reportFormEmergencyAction => 'Позвонить 112';

  @override
  String get reportFormSubmit => 'Отправить жалобу';

  @override
  String get reportFormCancel => 'Отмена';

  @override
  String get reportFormLoadingTitle => 'Загружаем форму';

  @override
  String get reportFormLoadingDescription => 'Одну минуту.';

  @override
  String get reportFormErrorTitle => 'Форма не открылась';

  @override
  String get reportFormOfflineTitle => 'Нет соединения';

  @override
  String get reportFormRetry => 'Повторить';

  @override
  String get reportFormErrorOwnContent =>
      'Нельзя пожаловаться на собственное содержимое.';

  @override
  String get reportFormErrorTargetNotFound =>
      'Это больше недоступно, поэтому пожаловаться нельзя.';

  @override
  String get reportFormErrorCategory =>
      'Эта причина не подходит к тому, на что вы жалуетесь. Выберите другую.';

  @override
  String get reportFormErrorGeneric =>
      'Жалоба не отправлена. Попробуйте ещё раз.';

  @override
  String get reportFormQueued =>
      'Нет соединения. Жалоба сохранена и будет отправлена, когда появится сеть.';

  @override
  String get reportSentTitle => 'Жалоба отправлена';

  @override
  String get reportSentBody => 'Модератор рассмотрит её и ответит вам.';

  @override
  String reportSentDetails(String number, String date) {
    return 'Обращение $number · ответ до $date';
  }

  @override
  String get reportSentExistingTitle => 'Вы уже жаловались на это';

  @override
  String get reportSentExistingBody =>
      'У нас есть ваша прежняя жалоба, новое обращение не создано.';

  @override
  String get reportSentDone => 'Готово';

  @override
  String reportQueuedSentSnackbar(String number) {
    return 'Ваша жалоба получена. Обращение $number.';
  }

  @override
  String get guestComplaintTitle => 'Пожаловаться';

  @override
  String get guestComplaintIntro =>
      'Пожаловаться можно без входа. Напишите подробности здесь или отправьте письмо.';

  @override
  String guestComplaintWrite(String email) {
    return 'Написать на $email';
  }

  @override
  String get guestComplaintEmailLabel => 'Ваш e-mail для ответа';

  @override
  String get guestComplaintEmailInvalid => 'Введите корректный e-mail.';

  @override
  String get guestComplaintSubmit => 'Отправить обращение';

  @override
  String get guestComplaintOffline =>
      'Нет соединения. Обращение не отправлено. Попробуйте, когда появится сеть.';

  @override
  String get guestComplaintSentTitle => 'Обращение зарегистрировано';

  @override
  String guestComplaintSentBody(String email) {
    return 'Ответ с номером обращения придёт на $email.';
  }
}
