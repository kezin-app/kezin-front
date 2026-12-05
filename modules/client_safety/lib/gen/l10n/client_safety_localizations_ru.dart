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

  @override
  String get safetyLoadingTitle => 'Загружаем';

  @override
  String get safetyErrorTitle => 'Не удалось загрузить';

  @override
  String get caseTitle => 'Ваша жалоба';

  @override
  String caseNumber(String number) {
    return 'Обращение $number';
  }

  @override
  String caseDeadline(String date) {
    return 'Ответ до $date';
  }

  @override
  String get caseTimeline => 'Ход рассмотрения';

  @override
  String get caseReply => 'Ответ';

  @override
  String get caseAppeal => 'Обжаловать';

  @override
  String get caseStatusReceived => 'Получено';

  @override
  String get caseStatusInReview => 'На рассмотрении';

  @override
  String get caseStatusAnswered => 'Есть ответ';

  @override
  String get caseStatusAppealed => 'Обжаловано';

  @override
  String get caseStatusClosed => 'Закрыто';

  @override
  String get caseStatusOther => 'Обновлено';

  @override
  String get caseOutcomeActionTaken => 'Меры приняты';

  @override
  String get caseOutcomeNoViolation => 'Нарушение не найдено';

  @override
  String get appealOutcomeUpheld => 'Обжалование удовлетворено';

  @override
  String get appealOutcomeRejected => 'В обжаловании отказано';

  @override
  String get appealOutcomeResolved => 'Обжалование рассмотрено';

  @override
  String get decisionTitle => 'Решение о вас';

  @override
  String get decisionRule => 'Правило';

  @override
  String get decisionFacts => 'На чём оно основано';

  @override
  String decisionDecidedOn(String date) {
    return 'Решено $date';
  }

  @override
  String decisionEndsOn(String date) {
    return 'Действует до $date';
  }

  @override
  String decisionAppealUntil(String date) {
    return 'Обжаловать можно до $date.';
  }

  @override
  String get appealTitle => 'Обжалование';

  @override
  String get appealIntro =>
      'Решение ещё раз рассмотрит человек. Можно добавить пояснение.';

  @override
  String get appealTextLabel => 'Пояснение (необязательно)';

  @override
  String get appealTextHelper =>
      'Если добавляете текст, напишите от 20 до 1000 символов.';

  @override
  String get appealSubmit => 'Отправить обжалование';

  @override
  String get appealSentTitle => 'Обжалование отправлено';

  @override
  String get appealSentBody =>
      'Его рассмотрит человек, а результат с причинами вы увидите в «Моих обращениях».';

  @override
  String get appealErrorWindowClosed => 'Срок обжалования прошёл.';

  @override
  String get appealErrorAlreadyFiled => 'Вы уже обжаловали это.';

  @override
  String get appealErrorNotAllowed => 'Это нельзя обжаловать.';

  @override
  String get appealErrorOffline => 'Нет соединения. Обжалование не отправлено.';

  @override
  String get caseOpenReply => 'Открыть ответ';

  @override
  String get blockScreenTitle => 'Блокировка';

  @override
  String get blockConfirmTitle => 'Заблокировать этого человека?';

  @override
  String get blockEffects =>
      'Он не увидит ваши встречи, не откроет ссылки на них, не сможет присоединиться, пригласить вас или написать вам. Его сообщения будут скрыты для вас. Ему об этом не сообщат.';

  @override
  String get blockConfirm => 'Заблокировать';

  @override
  String get blockedTitle => 'Человек заблокирован';

  @override
  String get blockedBody =>
      'Он больше не связан с вами и вашими встречами. Разблокировать можно в настройках.';

  @override
  String get blockAlsoReport => 'Также пожаловаться';

  @override
  String blockSnackbar(String name) {
    return '$name заблокирован';
  }

  @override
  String get blockUndo => 'Отменить';

  @override
  String get blockErrorNotAllowed => 'Этого человека нельзя заблокировать.';

  @override
  String get blockErrorSelf => 'Нельзя заблокировать себя.';

  @override
  String get blockErrorNotFound => 'Этот человек больше недоступен.';

  @override
  String get blockErrorOffline => 'Нет соединения. Для блокировки нужна сеть.';

  @override
  String get blockErrorGeneric => 'Не получилось. Попробуйте ещё раз.';

  @override
  String get blockedUsersTitle => 'Заблокированные';

  @override
  String get blockedUsersEmptyTitle => 'Нет заблокированных';

  @override
  String get blockedUsersEmptyDescription =>
      'Здесь появятся люди, которых вы заблокируете.';

  @override
  String get blockedUsersUnblock => 'Разблокировать';

  @override
  String get reportFormAlsoBlock => 'Также заблокировать пользователя';

  @override
  String get reportSentBlocked => 'Человек тоже заблокирован.';

  @override
  String get automatedDecisionTitle => 'Автоматическое ограничение';

  @override
  String automatedDecisionAppliedOn(String date) {
    return 'Применено $date';
  }

  @override
  String automatedDecisionLiftedOn(String date) {
    return 'Снято $date';
  }

  @override
  String get automatedDecisionWhatChanged => 'Что изменилось';

  @override
  String get automatedDecisionWhy => 'Почему';

  @override
  String get automatedDecisionHowToLift => 'Как снять';

  @override
  String get automatedDecisionAppeal => 'Ваше обжалование';

  @override
  String get automatedDecisionReviewNote =>
      'Человек рассмотрит обжалование в течение 3 рабочих дней.';

  @override
  String get automatedDecisionOpenAppeal => 'Открыть обжалование';

  @override
  String get appealAutomatedIntro =>
      'Человек рассмотрит это автоматическое решение в течение 3 рабочих дней. Можно добавить пояснение.';

  @override
  String get reportFormDepicted =>
      'Я человек на этом фото и возражаю против публикации';

  @override
  String get reportFormDepictedDescription =>
      'Фото скроется для всех, пока его рассматривает модератор.';

  @override
  String get reportSentPhotoHidden =>
      'Фото скрыто для всех до конца рассмотрения.';
}
