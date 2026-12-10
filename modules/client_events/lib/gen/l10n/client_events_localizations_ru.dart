// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientEventsLocalizationsRu extends ClientEventsLocalizations {
  ClientEventsLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get eventPageTitle => 'Встреча';

  @override
  String get eventPageLoadingTitle => 'Загружаем встречу';

  @override
  String get eventPageLoadingDescription => 'Одну секунду.';

  @override
  String get eventPageNotFoundTitle => 'Встреча не найдена';

  @override
  String get eventPageNotFoundDescription =>
      'Возможно, она удалена или больше недоступна.';

  @override
  String get eventPageBack => 'Назад';

  @override
  String get eventPageRetry => 'Повторить';

  @override
  String get eventPageErrorTitle => 'Не удалось загрузить встречу';

  @override
  String get eventPageOfflineTitle => 'Нет подключения';

  @override
  String get eventPageOfflineDescription =>
      'Подключитесь к интернету и повторите попытку.';

  @override
  String get eventPageRateLimitedTitle => 'Слишком много запросов';

  @override
  String get eventPageRateLimitedDescription => 'Повторите через минуту.';

  @override
  String get eventPageEnded => 'Встреча завершена';

  @override
  String get eventPageCancelled => 'Встреча отменена';

  @override
  String eventPageCancelledReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get eventPageAboutTitle => 'О встрече';

  @override
  String eventPageDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String eventPageTimeRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.Hm(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString – $endString';
  }

  @override
  String eventPageTimeStart(DateTime start) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString';
  }

  @override
  String eventPageParticipants(int participants, int capacity) {
    return 'Идёт $participants из $capacity';
  }

  @override
  String eventPageSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count места',
      many: 'Осталось $count мест',
      few: 'Осталось $count места',
      one: 'Осталось $count место',
    );
    return '$_temp0';
  }

  @override
  String get eventPageFull => 'Мест нет';

  @override
  String get eventPageFullWaitlist => 'Мест нет · Лист ожидания';

  @override
  String eventPageLanguages(String languages) {
    return 'Языки: $languages';
  }

  @override
  String get eventPageLanguageRu => 'русский';

  @override
  String get eventPageLanguageKk => 'казахский';

  @override
  String get eventPageLanguageEn => 'английский';

  @override
  String get eventPageLanguageOther => 'другой';

  @override
  String eventPageSkillLevel(String level) {
    return 'Уровень: $level';
  }

  @override
  String get eventPageSkillAny => 'любой';

  @override
  String get eventPageSkillBeginner => 'начинающий';

  @override
  String get eventPageSkillIntermediate => 'средний';

  @override
  String get eventPageSkillAdvanced => 'продвинутый';

  @override
  String eventPageEquipment(String equipment) {
    return 'Взять с собой: $equipment';
  }

  @override
  String eventPageCostOutside(int amount, String covers) {
    return 'Оплата вне Kezin: $amount ₸ — $covers';
  }

  @override
  String eventPageCostHowPaid(String howPaid) {
    return 'Как оплатить: $howPaid';
  }

  @override
  String get eventPageOrganizerTitle => 'Организатор';

  @override
  String eventPageOrganizerCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count встречи',
      many: '$count встреч',
      few: '$count встречи',
      one: '$count встреча',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count посещено',
      many: '$count посещено',
      few: '$count посещено',
      one: '$count посещена',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttendance(String rate) {
    return 'Явка $rate';
  }

  @override
  String eventPageOrganizerAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get eventPageOrganizerAttendanceNone => '—';

  @override
  String get eventPageCommercial => 'Коммерческий';

  @override
  String get eventPageWhereTitle => 'Где';

  @override
  String get eventPagePlaceTitle => 'Место встречи';

  @override
  String get eventPageMeetingPointTitle => 'Точка сбора';

  @override
  String eventPageOrganizerNameRole(String name) {
    return '$name · автор встречи';
  }

  @override
  String eventPageMeetLabel(String address) {
    return 'Сбор: $address';
  }

  @override
  String eventPageMeetLabelNote(String address, String note) {
    return 'Сбор: $address ($note)';
  }

  @override
  String eventPageVisitLabel(String address) {
    return 'Активность: $address';
  }

  @override
  String get eventPageRoute => 'Маршрут';

  @override
  String get eventPageMeetMarker => 'Место сбора';

  @override
  String get eventPageVisitMarker => 'Место встречи';

  @override
  String eventPagePlaceHoursOpen(String intervals) {
    return 'Открыто $intervals';
  }

  @override
  String get eventPagePlaceHoursClosed => 'В эту дату закрыто';

  @override
  String eventPagePlaceHoursAsOf(String hours, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$hours · по данным на $dateString';
  }

  @override
  String get eventPagePlaceHoursUnknown => 'Часы работы не указаны';

  @override
  String get eventEditorTitle => 'Новая встреча';

  @override
  String get eventEditorClose => 'Закрыть';

  @override
  String get eventEditorLoadingTitle => 'Открываем форму';

  @override
  String get eventEditorChoiceTitle => 'У вас есть незаконченная встреча';

  @override
  String get eventEditorChoiceDescription =>
      'Продолжите с того места, где остановились, или начните новую.';

  @override
  String get eventEditorContinueDraft => 'Продолжить черновик';

  @override
  String get eventEditorNewEvent => 'Новая встреча';

  @override
  String get eventEditorVisibilityLabel => 'Кто видит встречу';

  @override
  String get eventEditorVisibilityPublic => 'Публичная';

  @override
  String get eventEditorVisibilityPrivate => 'Приватная';

  @override
  String get eventEditorTitleLabel => 'Название';

  @override
  String get eventEditorDescriptionLabel => 'Описание';

  @override
  String get eventEditorCategoryLabel => 'Категория';

  @override
  String get eventEditorCategoryPlaceholder => 'Выберите категорию';

  @override
  String get eventEditorCategoriesEmpty => 'Категорий пока нет';

  @override
  String get eventEditorCategoriesFailed =>
      'Категории не загрузились. Введённое сохранено.';

  @override
  String get eventEditorStartDate => 'Дата начала';

  @override
  String get eventEditorStartTime => 'Время начала';

  @override
  String get eventEditorEndDate => 'Дата окончания';

  @override
  String get eventEditorEndTime => 'Время окончания';

  @override
  String get eventEditorTimezone => 'Время Алматы';

  @override
  String get eventEditorPickerConfirm => 'Подтвердить';

  @override
  String get eventEditorPickerDone => 'Готово';

  @override
  String get eventEditorCapacityLabel => 'Количество человек';

  @override
  String get eventEditorCapacityHelper => 'Включая вас, не меньше 2';

  @override
  String get eventEditorJoinPolicyLabel => 'Как присоединяются';

  @override
  String get eventEditorJoinOpen => 'Свободно';

  @override
  String get eventEditorJoinApproval => 'По одобрению';

  @override
  String get eventEditorJoinOpenDescription =>
      'Записываются сразу, пока есть места';

  @override
  String get eventEditorJoinApprovalDescription =>
      'Вы подтверждаете каждого участника';

  @override
  String get eventEditorSectionWhen => 'Когда';

  @override
  String get eventEditorSectionWhere => 'Где';

  @override
  String get eventEditorSectionWho => 'Кто может присоединиться';

  @override
  String get eventEditorSectionExtra => 'Дополнительно';

  @override
  String get eventEditorJoinAdjusted =>
      'Публичная встреча на 2 человека требует вашего одобрения каждой заявки, поэтому выбрано «По одобрению».';

  @override
  String get eventEditorLanguagesLabel => 'Языки встречи';

  @override
  String get eventEditorLanguagesAdd => 'Добавить язык';

  @override
  String get eventEditorLanguagesPlaceholder => 'Выберите языки';

  @override
  String get eventEditorLanguageRu => 'Русский';

  @override
  String get eventEditorLanguageKk => 'Казахский';

  @override
  String get eventEditorLanguageEn => 'Английский';

  @override
  String get eventEditorLanguageOther => 'Другой';

  @override
  String get eventEditorRestrictionCheckbox => 'Добавить ограничение';

  @override
  String get eventEditorRestrictionDescription =>
      'По возрасту или полу, всегда с причиной.';

  @override
  String get eventEditorAgeMinLabel => 'Минимальный возраст';

  @override
  String get eventEditorAgeMaxLabel => 'Максимальный возраст (необязательно)';

  @override
  String get eventEditorGenderLabel => 'Пол';

  @override
  String get eventEditorGenderPlaceholder => 'Любой';

  @override
  String get eventEditorGenderFemale => 'Женщины';

  @override
  String get eventEditorGenderMale => 'Мужчины';

  @override
  String get eventEditorJustificationLabel => 'Причина ограничения';

  @override
  String get eventEditorJustificationPlaceholder => 'Выберите причину';

  @override
  String get eventEditorJustificationComfort => 'Комфорт и доверие в группе';

  @override
  String get eventEditorJustificationAge => 'Занятие, подходящее по возрасту';

  @override
  String get eventEditorJustificationVenue => 'Требование места или закона';

  @override
  String get eventEditorSkillLabel => 'Уровень подготовки';

  @override
  String get eventEditorSkillPlaceholder => 'Не указан';

  @override
  String get eventEditorSkillAny => 'Любой уровень';

  @override
  String get eventEditorSkillBeginner => 'Начинающий';

  @override
  String get eventEditorSkillIntermediate => 'Средний';

  @override
  String get eventEditorSkillAdvanced => 'Продвинутый';

  @override
  String get eventEditorEquipmentLabel => 'Что взять с собой';

  @override
  String get eventEditorEquipmentPlaceholder => 'Например, кроссовки и вода';

  @override
  String get eventEditorErrorRequired => 'Заполните это поле';

  @override
  String get eventEditorErrorVisibility => 'Выберите: публичная или приватная';

  @override
  String eventEditorErrorLength(int min, int max) {
    return 'От $min до $max символов';
  }

  @override
  String get eventEditorErrorStartInPast => 'Начало должно быть в будущем';

  @override
  String get eventEditorErrorEndBeforeStart =>
      'Окончание должно быть позже начала';

  @override
  String get eventEditorErrorCapacity => 'Не меньше 2 человек: вы и ещё один';

  @override
  String get eventEditorErrorAgeBelowAdult => 'Минимум — 18 лет';

  @override
  String get eventEditorErrorAgeRange =>
      'Максимум не может быть меньше минимума';

  @override
  String get eventEditorErrorJustification => 'Выберите причину ограничения';

  @override
  String get eventEditorErrorRestrictionEmpty =>
      'Укажите возраст или пол либо уберите ограничение';

  @override
  String get eventPlaceTitle => 'Место встречи';

  @override
  String get eventPlaceTabPlaces => 'Популярные места';

  @override
  String get eventPlaceTabAddress => 'Ввести адрес';

  @override
  String get eventPlaceSearchLabel => 'Поиск по названию';

  @override
  String get eventPlaceFitsCategory => 'Подходит к моей категории';

  @override
  String get eventPlaceGroupNature => 'Природа';

  @override
  String get eventPlaceGroupVenues => 'Заведения';

  @override
  String get eventPlaceEmptyTitle => 'Места не найдены';

  @override
  String get eventPlaceEmptyDescription =>
      'Попробуйте другое название или введите адрес.';

  @override
  String get eventPlaceErrorTitle => 'Места не загрузились';

  @override
  String get eventPlaceErrorDescription => 'Адрес можно ввести вручную.';

  @override
  String get eventPlaceRetry => 'Повторить';

  @override
  String eventPlaceUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count встречи',
      many: '$count встреч',
      few: '$count встречи',
      one: '1 встреча',
      zero: 'Встреч пока нет',
    );
    return '$_temp0';
  }

  @override
  String eventPlaceHoursOpen(String hours) {
    return 'Открыто $hours';
  }

  @override
  String get eventPlaceClosedOnDate => 'В эту дату закрыто';

  @override
  String get eventPlaceHoursUnknown => 'Часы работы не указаны';

  @override
  String eventPlaceAsOf(String date) {
    return 'По состоянию на $date';
  }

  @override
  String get eventPlacePassRequired => 'Нужен пропуск';

  @override
  String get eventPlaceDetailTitle => 'Место';

  @override
  String get eventPlaceChoose => 'Выбрать это место';

  @override
  String get eventPlaceAbout => 'О месте';

  @override
  String get eventPlaceHowToGet => 'Как добраться';

  @override
  String get eventPlaceTips => 'Советы';

  @override
  String get eventPlaceWeeklyHours => 'Часы работы';

  @override
  String get eventPlaceDayClosed => 'Закрыто';

  @override
  String get eventPlaceClosedAtTime => 'Место закрыто в это время';

  @override
  String get eventPlaceAddressLabel => 'Адрес';

  @override
  String get eventPlaceAddressHint => 'Улица, дом или ориентир';

  @override
  String get eventPlaceAddressNoResults => 'Адреса не найдены';

  @override
  String get eventPlaceAddressUnavailableTitle => 'Поиск адреса недоступен';

  @override
  String get eventPlaceAddressUnavailableDescription =>
      'Можно сохранить адрес в том виде, как вы его ввели.';

  @override
  String get eventPlaceUseTyped => 'Использовать этот адрес';

  @override
  String get eventEditorLocationLabel => 'Место события';

  @override
  String get eventEditorLocationChoose => 'Выберите место или введите адрес';

  @override
  String get eventEditorLocationChange => 'Изменить';

  @override
  String get eventEditorLocationNoPoint => 'Точка на карте пока не задана';

  @override
  String get eventEditorMeetingPointLabel => 'Точка сбора (необязательно)';

  @override
  String get eventEditorMeetingPointAdd => 'Добавить точку сбора';

  @override
  String get eventEditorMeetingPointRemove => 'Убрать';

  @override
  String get eventEditorMeetingNoteLabel => 'Пояснение к точке сбора';

  @override
  String get eventEditorPhotosLabel => 'Фото';

  @override
  String get eventEditorPhotosHint =>
      'До 5 фото в формате JPEG, PNG или HEIC, до 10 МБ каждое. Первое — обложка.';

  @override
  String get eventEditorPhotosAdd => 'Добавить фото';

  @override
  String get eventEditorPhotosAltLabel => 'Описание фотографий';

  @override
  String get eventEditorPhotosAltHelper =>
      'Необязательно. Одно описание для всех фото: что на них, для тех, кто их не видит.';

  @override
  String get eventEditorPhotoCover => 'Обложка';

  @override
  String get eventEditorPhotoMoveLeft => 'Левее';

  @override
  String get eventEditorPhotoMoveRight => 'Правее';

  @override
  String eventEditorPhotoPosition(int index, int total) {
    return 'Фото $index из $total';
  }

  @override
  String get eventEditorPhotoRemove => 'Убрать фото';

  @override
  String eventEditorPhotoUploading(String filename) {
    return 'Загружаем $filename';
  }

  @override
  String eventEditorPhotoTooLarge(String filename) {
    return '$filename больше 10 МБ';
  }

  @override
  String eventEditorPhotoUnsupported(String filename) {
    return '$filename — не фото JPEG, PNG или HEIC';
  }

  @override
  String eventEditorPhotoUnreadable(String filename) {
    return '$filename не подошло и было убрано';
  }

  @override
  String eventEditorPhotoFailed(String filename) {
    return '$filename не загрузилось. Попробуйте добавить снова.';
  }

  @override
  String get eventEditorPhotoDismiss => 'Понятно';

  @override
  String get eventEditorPublish => 'Опубликовать';

  @override
  String get eventEditorPublishFixFields =>
      'Исправьте отмеченные поля. Черновик сохранён.';

  @override
  String get eventEditorPublished => 'Встреча опубликована';

  @override
  String get eventEditorUnderReview =>
      'Отправлено на проверку. Мы сообщим, когда будет решение.';

  @override
  String get eventEditorRestrictedTitle => 'Сейчас нельзя публиковать встречи';

  @override
  String get eventEditorRestrictedDescription =>
      'Организация встреч ограничена на вашем аккаунте. Черновик сохранён.';

  @override
  String get eventEditorRestrictedAppeal => 'Обжаловать';

  @override
  String get eventEditorRestrictedClose => 'Закрыть';

  @override
  String get eventEditorProhibitedTitle => 'В публикации отказано';

  @override
  String get eventEditorProhibitedDescription =>
      'Название или описание нарушает правило P19 Правил сообщества: встречи с сексуальной целью или для знакомств запрещены. Измените текст и попробуйте снова.';

  @override
  String get eventEditorProhibitedEdit => 'Изменить текст';

  @override
  String get eventEditorPhotoInvalid =>
      'Фото не подошло. Уберите его и добавьте снова.';

  @override
  String get eventEditorErrorPointMissing =>
      'Выберите адрес из поиска, чтобы задать точку на карте';

  @override
  String get eventPageUnderReview => 'На проверке';

  @override
  String get eventPageReturnedToDraft => 'Возвращена в черновик';

  @override
  String eventPageReturnReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get eventActionJoin => 'Присоединиться';

  @override
  String get eventActionJoinWaitlist => 'В лист ожидания';

  @override
  String get eventActionFullHint =>
      'Свободных мест нет. Можно встать в лист ожидания.';

  @override
  String get eventActionGoing => 'Вы идёте';

  @override
  String get eventActionRequested => 'Запрос отправлен';

  @override
  String get eventActionWaitlisted => 'Вы в листе ожидания';

  @override
  String eventActionWaitlistedPosition(int position) {
    return 'Вы в листе ожидания, позиция $position';
  }

  @override
  String get eventActionRestricted =>
      'Это событие недоступно для вашего профиля.';

  @override
  String eventActionRestrictedWith(String restriction) {
    return 'Это событие недоступно для вашего профиля: $restriction';
  }

  @override
  String eventActionRestrictionNotice(String reason) {
    return 'Для участия в этом событии нужно одобрение Организатора. $reason';
  }

  @override
  String get eventActionAppeal => 'Обжаловать';

  @override
  String get eventActionGenderTitle => 'Какой пол указать?';

  @override
  String get eventActionGenderDescription =>
      'Это событие для одного пола. Ваш ответ остаётся приватным и никому не показывается.';

  @override
  String get eventActionGenderFemale => 'Женский';

  @override
  String get eventActionGenderMale => 'Мужской';

  @override
  String get eventActionRetry => 'Повторить';

  @override
  String get eventActionErrorFull =>
      'Места только что закончились. Можно встать в лист ожидания.';

  @override
  String get eventActionErrorRestriction =>
      'Вы не подходите под ограничение этого события.';

  @override
  String get eventActionErrorNotJoinable =>
      'Сейчас присоединиться к событию нельзя.';

  @override
  String get eventActionErrorConfirmationWindow =>
      'Подтвердить участие можно только в последние 24 часа до начала.';

  @override
  String get eventActionErrorOrganizer => 'Вы организуете это событие.';

  @override
  String get eventActionErrorJoinRight =>
      'Это частное событие. Нужно приглашение или его ссылка.';

  @override
  String get eventActionErrorGate =>
      'Завершите шаги с телефоном и соглашением, чтобы присоединиться.';

  @override
  String get eventActionErrorStateChanged =>
      'Ваш статус изменился. Страница обновлена.';

  @override
  String get eventActionErrorUnavailable => 'Это событие недоступно.';

  @override
  String get eventActionErrorGeneric =>
      'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get eventActionErrorOffline => 'Нет соединения. Ничего не отправлено.';

  @override
  String get pendingJoinLabel => 'присоединением к событию';

  @override
  String get pendingJoinFullTitle => 'Мест больше нет. Встать в лист ожидания?';

  @override
  String get pendingJoinFullConfirm => 'В лист ожидания';

  @override
  String get pendingJoinFullCancel => 'Не сейчас';

  @override
  String get eventActionCancelRequest => 'Отменить запрос';

  @override
  String get eventEditTitle => 'Изменить встречу';

  @override
  String get eventEditorSave => 'Сохранить';

  @override
  String get eventEditorSaved => 'Сохранено';

  @override
  String get eventEditorSavedHidden =>
      'Сохранено. Встреча скрыта, пока модератор не проверит новый текст.';

  @override
  String get eventEditNoticeTitle => 'Участников предупредим';

  @override
  String get eventEditNoticeDescription =>
      'Вы изменили дату, время или место. Записавшиеся и ожидающие получат уведомление, их подтверждения сбросятся, а выйти можно будет без штрафа в течение 24 часов.';

  @override
  String get eventEditNoticeConfirm => 'Сохранить изменения';

  @override
  String get eventEditNoticeKeep => 'Продолжить правку';

  @override
  String get eventEditErrorCapacity =>
      'Количество мест не может быть меньше числа записавшихся.';

  @override
  String get eventEditErrorRestriction =>
      'Ограничение нельзя добавить, когда уже есть участники. Отмените встречу и создайте заново.';

  @override
  String get eventEditErrorNotEditable => 'Эту встречу больше нельзя изменить.';

  @override
  String get eventEditLoadErrorTitle => 'Встреча не загрузилась';

  @override
  String get eventEditLoadRetry => 'Повторить';

  @override
  String get eventActionsButton => 'Действия';

  @override
  String get eventActionsTitle => 'Действия';

  @override
  String get eventActionEdit => 'Изменить';

  @override
  String get eventPageHidden => 'Скрыта до проверки';

  @override
  String get eventActionLeaveWaitlist => 'Выйти из листа ожидания';

  @override
  String get eventActionConfirm => 'Я приду';

  @override
  String get eventActionReconfirm => 'Подтвердить снова: я приду';

  @override
  String get eventActionReconfirmHint =>
      'Организатор изменил дату, время или место. Подтвердите ещё раз.';

  @override
  String get eventActionGoingConfirmed => 'Вы идёте, подтверждено участие';

  @override
  String get eventActionConfirmPromptTitle => 'Вы придёте?';

  @override
  String get eventActionConfirmPromptDescription =>
      'Событие начнётся в ближайшие 24 часа. Сообщите Организатору, что придёте.';

  @override
  String get eventActionConfirmLater => 'Позже';

  @override
  String get eventActionLeave => 'Выйти';

  @override
  String get eventLeaveTitle => 'Выйти из события?';

  @override
  String get eventLeaveSeatFreed => 'Ваше место достанется другому человеку.';

  @override
  String get eventLeaveLateWithdrawal =>
      'До события меньше 2 часов. Выход сейчас будет записан приватно как поздний отказ.';

  @override
  String get eventLeaveNoImpact =>
      'Организатор недавно изменил событие, поэтому выход не повлияет на вашу историю.';

  @override
  String get eventLeavePrivateNote =>
      'Адрес, список участников и чат сразу станут недоступны вам.';

  @override
  String get eventLeaveConfirm => 'Выйти';

  @override
  String get eventLeaveCancel => 'Остаться';

  @override
  String get eventPageChatEntry => 'Чат';

  @override
  String get privateLinkTitle => 'Ссылка-приглашение';

  @override
  String get privateLinkLoadErrorTitle => 'Не удалось загрузить ссылку';

  @override
  String get privateLinkLoadErrorDescription =>
      'Проверьте соединение и попробуйте снова.';

  @override
  String get privateLinkRetry => 'Повторить';

  @override
  String get privateLinkEmptyTitle => 'Ссылки-приглашения пока нет';

  @override
  String get privateLinkEmptyDescription =>
      'Создайте ссылку и отправьте её тем, кого хотите пригласить. Она работает до начала встречи.';

  @override
  String get privateLinkCreate => 'Создать ссылку';

  @override
  String privateLinkValidUntil(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Действует до $dateString, $timeString';
  }

  @override
  String privateLinkUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По ней присоединились $count человека',
      many: 'По ней присоединились $count человек',
      few: 'По ней присоединились $count человека',
      one: 'По ней присоединился 1 человек',
      zero: 'По ней ещё никто не присоединился',
    );
    return '$_temp0';
  }

  @override
  String privateLinkUsesOf(int count, int max) {
    return 'Присоединились $count из $max';
  }

  @override
  String get privateLinkShare => 'Поделиться ссылкой';

  @override
  String get privateLinkCopy => 'Скопировать ссылку';

  @override
  String get privateLinkCopied => 'Скопировано';

  @override
  String get privateLinkExpiryLabel => 'Дата окончания';

  @override
  String get privateLinkExpiryHelper =>
      'Необязательно. После начала встречи ссылка не работает в любом случае.';

  @override
  String get privateLinkPickerConfirm => 'Готово';

  @override
  String get privateLinkMaxUsesLabel => 'Число присоединений';

  @override
  String get privateLinkMaxUsesHelper => '0 означает без ограничения.';

  @override
  String get privateLinkSaveLimits => 'Сохранить ограничения';

  @override
  String get privateLinkRegenerate => 'Создать новую ссылку';

  @override
  String get privateLinkRegenerateTitle => 'Создать новую ссылку?';

  @override
  String get privateLinkRegenerateDescription =>
      'Старая ссылка сразу перестанет работать.';

  @override
  String get privateLinkRevoke => 'Отозвать ссылку';

  @override
  String get privateLinkRevokeTitle => 'Отозвать ссылку?';

  @override
  String get privateLinkRevokeDescription =>
      'Ссылка сразу перестанет работать. Позже можно создать новую.';

  @override
  String get privateLinkCancel => 'Отмена';

  @override
  String get privateLinkErrorExpiry =>
      'Дата окончания должна быть в будущем и до начала встречи.';

  @override
  String get privateLinkErrorMaxUses =>
      'Лимит не может быть меньше числа уже присоединившихся.';

  @override
  String get privateLinkErrorStarted =>
      'Встреча уже началась, ссылку больше нельзя изменить.';

  @override
  String get privateLinkErrorOffline => 'Нет соединения. Попробуйте снова.';

  @override
  String get privateLinkErrorGeneric =>
      'Что-то пошло не так. Попробуйте снова.';

  @override
  String get eventCancelAction => 'Отменить встречу';

  @override
  String get eventCancelTitle => 'Отменить встречу?';

  @override
  String get eventCancelDescription =>
      'Выберите причину. Записавшиеся и ожидающие получат уведомление. Если никто не записался или никто, кроме вас, не подтвердил участие, отмена не учитывается в вашей репутации.';

  @override
  String get eventCancelReasonWeather => 'Погода или форс-мажор';

  @override
  String get eventCancelReasonNotEnough => 'Недостаточно участников';

  @override
  String get eventCancelReasonCannotAttend => 'Я не смогу прийти';

  @override
  String get eventCancelReasonVenue => 'Место недоступно';

  @override
  String get eventCancelReasonOther => 'Другое';

  @override
  String get eventCancelTextLabel => 'Расскажите подробнее';

  @override
  String get eventCancelSubmit => 'Отменить встречу';

  @override
  String get eventCancelKeep => 'Оставить встречу';

  @override
  String get eventCancelDone => 'Встреча отменена';

  @override
  String get eventCancelNotCounted =>
      'Встреча отменена. Это не учитывается в вашей репутации.';

  @override
  String get eventCancelNotCancellable => 'Эту встречу больше нельзя отменить.';

  @override
  String get eventMembersTitle => 'Участники';

  @override
  String get eventMembersOrganizer => 'Организатор';

  @override
  String get eventMembersLoading => 'Загружаем участников';

  @override
  String get eventMembersShowMore => 'Показать ещё';

  @override
  String get eventShare => 'Поделиться';

  @override
  String get eventShareAskOrganizer =>
      'Попросите организатора прислать приглашение';

  @override
  String get eventShareNoLinkTitle => 'Ссылки-приглашения пока нет';

  @override
  String get eventShareNoLinkDescription =>
      'Создайте ссылку, чтобы поделиться этой закрытой встречей.';

  @override
  String get eventShareCreateLink => 'Создать ссылку';

  @override
  String get eventActionShowQr => 'Показать QR';

  @override
  String get eventActionQrWindow =>
      'QR-код действует с 1 часа до начала и до 2 часов после окончания встречи.';

  @override
  String get eventSaveAdd => 'Сохранить событие';

  @override
  String get eventSaveRemove => 'Убрать из сохранённых';

  @override
  String get eventSaveFailedAdd =>
      'Не удалось сохранить событие. Попробуйте ещё раз.';

  @override
  String get eventSaveFailedRemove =>
      'Не удалось убрать событие из сохранённых. Попробуйте ещё раз.';

  @override
  String get pendingSaveLabel => 'сохранением события';

  @override
  String get eventActionDuplicate => 'Дублировать';

  @override
  String get eventPageMenu => 'Ещё';

  @override
  String get eventPageReport => 'Пожаловаться';

  @override
  String get eventPageReportPhoto => 'Пожаловаться на фото';

  @override
  String get privateInviteTitle => 'Закрытая встреча';

  @override
  String get privateInvitePrivate => 'Закрытая';

  @override
  String privateInviteWhen(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString';
  }

  @override
  String privateInviteOrganizer(String name) {
    return 'Организатор: $name';
  }

  @override
  String get privateInviteHidden =>
      'Место и участники станут видны после присоединения.';

  @override
  String get privateInviteJoin => 'Присоединиться';

  @override
  String get privateInviteInvalidTitle => 'Приглашение больше не действует';

  @override
  String get privateInviteInvalidDescription =>
      'Попросите организатора прислать новую ссылку.';

  @override
  String get privateInviteCancelledTitle => 'Встреча отменена';

  @override
  String get privateInviteCancelledDescription =>
      'Организатор отменил эту встречу.';

  @override
  String get pendingJoinPrivateLabel => 'присоединением к закрытой встрече';

  @override
  String get eventOrganizerTitle => 'Участники';

  @override
  String get eventOrganizerButton => 'Участники';

  @override
  String get eventRequestsTitle => 'Заявки на участие';

  @override
  String get eventRequestsEmpty => 'Заявок для решения нет';

  @override
  String get eventRequestsApprove => 'Одобрить';

  @override
  String get eventRequestsDecline => 'Отклонить';

  @override
  String eventRequestsApproved(String name) {
    return '$name: заявка одобрена';
  }

  @override
  String eventRequestsApprovedWaitlist(String name) {
    return '$name: заявка одобрена, человек первым в списке ожидания';
  }

  @override
  String eventRequestsDeclined(String name) {
    return '$name: заявка отклонена';
  }

  @override
  String get eventRequestsClosed =>
      'Встреча началась или отменена, решения по заявкам больше недоступны.';

  @override
  String get eventRequestsLoadError => 'Заявки не загрузились';

  @override
  String get eventRequestsRetry => 'Повторить';

  @override
  String get eventActionScanQr => 'Сканировать QR-код';

  @override
  String get eventInvite => 'Пригласить';

  @override
  String get inviteTitle => 'Пригласить людей';

  @override
  String get inviteSearchLabel => 'Имя';

  @override
  String get inviteSearchPlaceholder => 'Поиск по отображаемому имени';

  @override
  String get inviteSearchHelper => 'Поиск идёт только по отображаемому имени.';

  @override
  String get inviteNobodyFound => 'Никого не найдено';

  @override
  String get inviteAlreadyGoing => 'Уже участвует';

  @override
  String get inviteAlreadyInvited => 'Приглашён';

  @override
  String get inviteSend => 'Отправить приглашения';

  @override
  String inviteSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправить $count приглашения',
      many: 'Отправить $count приглашений',
      few: 'Отправить $count приглашения',
      one: 'Отправить 1 приглашение',
    );
    return '$_temp0';
  }

  @override
  String get inviteSent => 'Приглашения отправлены';

  @override
  String inviteRemaining(int count, int limit) {
    return 'Сегодня можно отправить ещё $count (не больше $limit в день).';
  }

  @override
  String inviteNoneLeft(int limit) {
    return 'Вы отправили все $limit приглашений на сегодня. Попробуйте завтра.';
  }

  @override
  String inviteLimitReached(int limit) {
    return 'Не больше $limit приглашений в день.';
  }

  @override
  String get inviteRestricted => 'Приглашения приостановлены';

  @override
  String inviteRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'До $dateString';
  }

  @override
  String get inviteErrorCooldown => 'Приглашения пока приостановлены.';

  @override
  String get inviteErrorLimit => 'Дневной лимит приглашений исчерпан.';

  @override
  String get eventRosterTitle => 'Кто идёт';

  @override
  String eventRosterCounts(int confirmed, int unconfirmed) {
    return '$confirmed подтвердили · $unconfirmed не подтвердили';
  }

  @override
  String get eventRosterEmpty => 'Пока никто не записался';

  @override
  String get eventRosterConfirmedCaption => 'Подтвердил';

  @override
  String get eventRosterUnconfirmedCaption => 'Не подтвердил';

  @override
  String get eventRosterLoadError => 'Список не загрузился';

  @override
  String get eventRosterRetry => 'Повторить';

  @override
  String get eventReleaseAction => 'Освободить неподтверждённые места';

  @override
  String get eventReleaseTitle => 'Освободить неподтверждённые места?';

  @override
  String get eventReleaseDescription =>
      'Те, кто не подтвердил участие, выйдут из встречи, а места перейдут людям из списка ожидания по очереди. Они получат уведомление об освобождении места.';

  @override
  String get eventReleaseConfirm => 'Освободить';

  @override
  String get eventReleaseCancel => 'Оставить';

  @override
  String eventReleaseDone(int released) {
    String _temp0 = intl.Intl.pluralLogic(
      released,
      locale: localeName,
      other: 'Освобождено $released места',
      many: 'Освобождено $released мест',
      few: 'Освобождено $released места',
      one: 'Освобождено 1 место',
      zero: 'Никто не освобождён',
    );
    return '$_temp0';
  }

  @override
  String get eventReleaseNotYet =>
      'Освобождение откроется за 2 часа до начала.';

  @override
  String get eventWaitlistTitle => 'Список ожидания';

  @override
  String get eventWaitlistEmpty => 'Список ожидания пуст';

  @override
  String get eventWaitlistPromote => 'Перевести в участники';

  @override
  String eventWaitlistPromoteTitle(String name) {
    return 'Перевести $name в участники?';
  }

  @override
  String get eventWaitlistPromoteDescription =>
      'Человек получит место вне очереди и узнает об этом.';

  @override
  String eventWaitlistPromoted(String name) {
    return '$name теперь участвует';
  }

  @override
  String get eventWaitlistFull =>
      'Нет свободного места, чтобы перевести человека.';

  @override
  String get eventWaitlistClosed =>
      'Встреча началась, перевод больше недоступен.';

  @override
  String invitationFrom(String name) {
    return '$name приглашает вас';
  }

  @override
  String get invitationDecline => 'Отклонить';

  @override
  String get invitationReport => 'Пожаловаться';

  @override
  String invitationReported(String number) {
    return 'Жалоба отправлена. Обращение $number';
  }

  @override
  String get invitationBlockSender => 'Заблокировать';

  @override
  String get invitationGone => 'Это приглашение больше не действует.';

  @override
  String eventPageChatEntryUnread(String count) {
    return 'Чат · $count';
  }

  @override
  String get eventCalendarAdd => 'Добавить в календарь';

  @override
  String get eventCalendarAdded => 'Добавлено в календарь';

  @override
  String get eventCalendarNotAdded =>
      'Встреча не добавлена в календарь. Если у Kezin нет доступа к календарю, разрешите его в настройках телефона.';

  @override
  String get eventActionCheckOff => 'Кто был';

  @override
  String eventAttendanceMarked(int marked, int total) {
    return 'Отмечено $marked из $total';
  }

  @override
  String eventAttendanceCame(int came, int total) {
    return 'Пришли $came из $total';
  }

  @override
  String get eventAttendanceNotRecorded => 'Явка не отмечена';
}
