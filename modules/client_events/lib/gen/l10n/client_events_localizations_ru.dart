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
  String get eventEditorLoadingTitle => 'Открываем редактор';

  @override
  String get eventEditorContinueDraft => 'Продолжить черновик';

  @override
  String get eventEditorNewEvent => 'Новая встреча';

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
  String get eventEditorCategoriesEmpty => 'Категорий пока нет';

  @override
  String get eventEditorCategoriesFailed =>
      'Категории не загрузились. Введённое сохранено.';

  @override
  String get eventEditorStartTime => 'Время начала';

  @override
  String get eventEditorEndTime => 'Время окончания';

  @override
  String get eventEditorTimezone => 'Алматы (UTC+5)';

  @override
  String get eventEditorCapacityLabel => 'Вместимость';

  @override
  String get eventEditorCapacityHelper =>
      'Минимум 2: вы и хотя бы один участник';

  @override
  String get eventEditorJoinPolicyLabel => 'Как записываются участники';

  @override
  String get eventEditorJoinOpen => 'Открытая';

  @override
  String get eventEditorJoinApproval => 'По заявке';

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
      'Для публичных встреч на двоих вы сами подтверждаете участника. Встреча пройдёт проверку перед публикацией.';

  @override
  String get eventEditorLanguagesLabel => 'Языки встречи';

  @override
  String get eventEditorLanguageRu => 'Русский';

  @override
  String get eventEditorLanguageKk => 'Қазақша';

  @override
  String get eventEditorLanguageEn => 'English';

  @override
  String get eventEditorLanguageOther => 'Другой';

  @override
  String get eventEditorRestrictionCheckbox => 'Ограничение участия';

  @override
  String get eventEditorRestrictionDescription =>
      'Возраст от 18 или только для женщин / мужчин — с обоснованием';

  @override
  String get eventEditorAgeMinLabel => 'Минимальный возраст';

  @override
  String get eventEditorAgeMaxLabel => 'Максимальный возраст (необязательно)';

  @override
  String get eventEditorJustificationLabel => 'Почему ограничение';

  @override
  String get eventEditorJustificationPlaceholder => 'Выберите из списка';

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
  String get eventEditorSkillBeginner => 'Начальный';

  @override
  String get eventEditorSkillIntermediate => 'Средний';

  @override
  String get eventEditorSkillAdvanced => 'Продвинутый';

  @override
  String get eventEditorEquipmentLabel => 'Снаряжение';

  @override
  String get eventEditorEquipmentPlaceholder => 'Например, кроссовки и вода';

  @override
  String eventEditorErrorLength(int min, int max) {
    return 'От $min до $max символов';
  }

  @override
  String get eventEditorErrorStartInPast => 'Это время уже прошло';

  @override
  String get eventEditorErrorEndBeforeStart => 'Конец должен быть позже начала';

  @override
  String get eventEditorErrorCapacity => 'Минимум 2 участника: вы и ещё один';

  @override
  String get eventEditorErrorAgeBelowAdult => 'Минимум — 18 лет';

  @override
  String get eventEditorErrorAgeRange =>
      'Максимум не может быть меньше минимума';

  @override
  String get eventEditorErrorJustification =>
      'Выберите обоснование — без него опубликовать нельзя';

  @override
  String get eventEditorErrorRestrictionEmpty =>
      'Выберите, кто может записаться, либо уберите ограничение';

  @override
  String get eventPlaceTitle => 'Место встречи';

  @override
  String get eventPlaceEnterAddress => 'Ввести адрес';

  @override
  String get eventPlaceSearchLabel => 'Название места';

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
  String get eventPlaceAllCategories => 'Все';

  @override
  String get eventPlaceGroupNatureHint => 'Горы, тропы, парки, озёра';

  @override
  String get eventPlaceGroupVenuesHint => 'Кафе, антикафе, студии, залы';

  @override
  String eventPlaceFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count места',
      many: 'Найдено $count мест',
      few: 'Найдено $count места',
      one: 'Найдено $count место',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceNotInCatalog =>
      'Не нашли нужное место? Нажмите «Ввести адрес» — встреча будет показана с адресом без карточки места.';

  @override
  String get eventPlaceEmptyCategoryDescription =>
      'Выберите «Все» или введите адрес.';

  @override
  String get eventPlaceCatalogErrorTitle => 'Каталог мест не загрузился';

  @override
  String get eventPlaceCatalogErrorDescription =>
      'Проверьте интернет и повторите. Адрес можно ввести вручную — кнопка внизу.';

  @override
  String eventPlaceMeetupsHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count встречи здесь',
      many: '$count встреч здесь',
      few: '$count встречи здесь',
      one: '$count встреча здесь',
      zero: 'Встреч пока нет',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceAddressTitle => 'Адрес встречи';

  @override
  String get eventPlacePopularTitle => 'Популярные места';

  @override
  String get eventPlaceBrowseEmptyDescription => 'Попробуйте другое название.';

  @override
  String get eventPlaceBrowseEmptyCategoryDescription =>
      'Выберите «Все» или другую категорию.';

  @override
  String get eventPlaceBrowseErrorDescription =>
      'Проверьте интернет и повторите.';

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
  String get eventPlaceAccessRules => 'Правила доступа';

  @override
  String get eventPlaceSeason => 'Сезон';

  @override
  String get eventPlaceEntry => 'Вход';

  @override
  String get eventPlacePass => 'Пропуск';

  @override
  String get eventPlacePassNeeded => 'Нужен';

  @override
  String get eventPlacePassNotNeeded => 'Не нужен';

  @override
  String get eventPlaceCreateHere => 'Создать встречу здесь';

  @override
  String get eventPlaceEventsTitle => 'Ближайшие встречи здесь';

  @override
  String get eventPlaceEventWaitlist => 'Лист ожидания';

  @override
  String eventPlaceEventWaitlistPosition(int position) {
    return 'Лист ожидания: №$position';
  }

  @override
  String eventPlaceEventOrganizerStats(int count, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count встречи',
      many: '$count встреч',
      few: '$count встречи',
      one: '$count встреча',
    );
    return '$_temp0 · явка $rate';
  }

  @override
  String get eventPlacePageErrorTitle => 'Место не загрузилось';

  @override
  String get eventPlacePageErrorDescription => 'Попробуйте ещё раз чуть позже.';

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
  String get eventEditorLocationNoPoint => 'Точка на карте пока не задана';

  @override
  String get eventEditorMeetingPointLabel => 'Точка сбора';

  @override
  String get eventEditorPhotosLabel => 'Фото';

  @override
  String get eventEditorPhotosAdd => 'Добавить фото';

  @override
  String get eventEditorPhotosAltLabel => 'Описание фото';

  @override
  String get eventEditorPhotosAltHelper =>
      'Необязательно · одно описание для всех фото';

  @override
  String get eventEditorPhotoRemove => 'Убрать фото';

  @override
  String get eventEditorPhotoTooLarge => 'Файл больше 10 МБ';

  @override
  String get eventEditorPhotoUnsupported => 'Подходят только JPEG, PNG и HEIC';

  @override
  String get eventEditorPhotoUnreadable =>
      'Фото не подошло и не будет добавлено';

  @override
  String get eventEditorPublish => 'Опубликовать';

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
  String get eventEditorProhibitedTitle => 'Правило P19';

  @override
  String get eventEditorProhibitedDescription =>
      'Kezin не для знакомств и встреч с интимными целями. Измените описание, чтобы продолжить.';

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
      'Эта встреча недоступна для вашего профиля.';

  @override
  String eventActionRestrictedWith(String restriction) {
    return 'Эта встреча недоступна для вашего профиля: $restriction';
  }

  @override
  String eventActionRestrictionNotice(String reason) {
    return 'Для участия в этой встрече нужно одобрение Организатора. $reason';
  }

  @override
  String get eventActionAppeal => 'Обжаловать';

  @override
  String get eventActionGenderTitle => 'Какой пол указать?';

  @override
  String get eventActionGenderDescription =>
      'Это встреча для одного пола. Ваш ответ остаётся приватным и никому не показывается.';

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
      'Вы не подходите под ограничение этой встречи.';

  @override
  String get eventActionErrorNotJoinable =>
      'Сейчас присоединиться к встрече нельзя.';

  @override
  String get eventActionErrorConfirmationWindow =>
      'Подтвердить участие можно только в последние 24 часа до начала.';

  @override
  String get eventActionErrorOrganizer => 'Вы организуете эту встречу.';

  @override
  String get eventActionErrorJoinRight =>
      'Это частная встреча. Нужно приглашение или его ссылка.';

  @override
  String get eventActionErrorGate =>
      'Завершите шаги с телефоном и соглашением, чтобы присоединиться.';

  @override
  String get eventActionErrorStateChanged =>
      'Ваш статус изменился. Страница обновлена.';

  @override
  String get eventActionErrorUnavailable => 'Эта встреча недоступна.';

  @override
  String get eventActionErrorGeneric =>
      'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get eventActionErrorOffline => 'Нет соединения. Ничего не отправлено.';

  @override
  String get pendingJoinLabel => 'присоединением к встрече';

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
  String get eventEditNoticeTitle => 'Сохранить изменения?';

  @override
  String eventEditNoticeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count участника и люди из листа ожидания получат уведомление об изменениях.',
      many:
          '$count участников и люди из листа ожидания получат уведомление об изменениях.',
      few:
          '$count участника и люди из листа ожидания получат уведомление об изменениях.',
      one:
          '$count участник и люди из листа ожидания получат уведомление об изменениях.',
      zero: 'Записавшиеся и люди из листа ожидания получат уведомление об изменениях.',
    );
    return '$_temp0 Подтверждения сбросятся, 24 часа можно выйти без последствий.';
  }

  @override
  String get eventEditNoticeConfirm => 'Сохранить и уведомить';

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
      'Встреча начнётся в ближайшие 24 часа. Сообщите Организатору, что придёте.';

  @override
  String get eventActionConfirmLater => 'Позже';

  @override
  String get eventActionLeave => 'Выйти';

  @override
  String get eventLeaveTitle => 'Выйти из встречи?';

  @override
  String get eventLeaveSeatFreed => 'Ваше место достанется другому человеку.';

  @override
  String get eventLeaveLateWithdrawal =>
      'До встречи меньше 2 часов. Выход сейчас будет записан приватно как поздний отказ.';

  @override
  String get eventLeaveNoImpact =>
      'Организатор недавно изменил встречу, поэтому выход не повлияет на вашу историю.';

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
  String get eventSaveAdd => 'Сохранить встречу';

  @override
  String get eventSaveRemove => 'Убрать из сохранённых';

  @override
  String get eventSaveFailedAdd =>
      'Не удалось сохранить встречу. Попробуйте ещё раз.';

  @override
  String get eventSaveFailedRemove =>
      'Не удалось убрать встречу из сохранённых. Попробуйте ещё раз.';

  @override
  String get pendingSaveLabel => 'сохранением встречи';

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

  @override
  String get eventEditorCancel => 'Отмена';

  @override
  String get eventEditorDone => 'Готово';

  @override
  String get eventEditorAdd => 'Добавить';

  @override
  String get eventEditorChange => 'Изменить';

  @override
  String eventEditorEditBlock(String block) {
    return 'Изменить: $block';
  }

  @override
  String eventEditorAddBlock(String block) {
    return 'Добавить: $block';
  }

  @override
  String eventEditorRemaining(int count) {
    return 'Осталось заполнить: $count';
  }

  @override
  String eventEditorErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ошибки на странице',
      many: '$count ошибок на странице',
      few: '$count ошибки на странице',
      one: '$count ошибка на странице',
    );
    return '$_temp0';
  }

  @override
  String get eventEditorErrorsMessage =>
      'Исправьте блоки ниже — черновик сохранён.';

  @override
  String get eventEditorDraftOfferTitle => 'Продолжить черновик?';

  @override
  String eventEditorDraftOfferSummary(String title, String savedAt) {
    return '«$title» · сохранено $savedAt. Можно продолжить или начать новую встречу.';
  }

  @override
  String get eventEditorDraftOfferHint =>
      'Можно продолжить или начать новую встречу.';

  @override
  String get eventEditorDraftRestored => 'Черновик восстановлен';

  @override
  String get eventEditorStartOver => 'Начать заново';

  @override
  String get eventEditorDeleteDraftTitle => 'Удалить черновик?';

  @override
  String get eventEditorDeleteDraftDescription =>
      'Черновик и добавленные фото будут удалены — восстановить их нельзя. Опубликованные встречи не затрагиваются.';

  @override
  String get eventEditorDeleteDraftConfirm => 'Удалить черновик';

  @override
  String get eventEditorOfflineTitle => 'Нет сети';

  @override
  String get eventEditorOfflineMessage =>
      'Черновик сохраняется на устройстве и отправится, когда появится интернет. Опубликовать пока нельзя.';

  @override
  String get eventEditorPublishFailed =>
      'Не удалось опубликовать. Черновик сохранён';

  @override
  String get eventEditorSaveFailed => 'Не удалось сохранить изменения';

  @override
  String get eventEditorProhibitedOpenRule => 'Открыть правило';

  @override
  String get eventEditorReviewTitle => 'Эта встреча пройдёт проверку';

  @override
  String get eventEditorReviewMessage =>
      'Встречи на двоих и встречи с ограничением по полу всегда проверяет модератор перед публикацией — обычно до 2 часов.';

  @override
  String get eventEditorDuplicatedTitle => 'Скопировано всё, кроме дат';

  @override
  String get eventEditorDuplicatedMessage =>
      'Участники, чат и записи не переносятся. Укажите новые дату и время.';

  @override
  String get eventEditorPublishedTitle => 'Встреча опубликована';

  @override
  String get eventEditorPublishedPrivate =>
      'Приватная встреча видна по ссылке. Поделитесь ею с теми, кого хотите позвать.';

  @override
  String get eventEditorPublishedPublic => 'Встречу видно в ленте и поиске.';

  @override
  String get eventEditorOpenEvent => 'Открыть встречу';

  @override
  String get eventEditorShare => 'Поделиться';

  @override
  String get eventEditorUnderReviewTitle => 'Отправлена на проверку';

  @override
  String get eventEditorUnderReviewMessage =>
      'Обычно решение занимает до 2 часов (09:00–23:00), максимум 24 часа. Пришлём уведомление, когда встреча появится в ленте.';

  @override
  String get eventEditorToEvent => 'К встрече';

  @override
  String get eventEditorToHome => 'На главную';

  @override
  String eventEditorSavedNotified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено. $count человека уведомлены',
      many: 'Сохранено. $count человек уведомлены',
      few: 'Сохранено. $count человека уведомлены',
      one: 'Сохранено. $count человек уведомлён',
    );
    return '$_temp0';
  }

  @override
  String get eventEditLateTitle => 'До начала меньше 2 часов';

  @override
  String get eventEditLateDescription =>
      'Участники уже подтвердили участие. Если после изменения половина из них откажется, правка засчитается как отмена встречи.';

  @override
  String get eventEditLateConfirm => 'Всё равно сохранить';

  @override
  String get eventEditCapacityTitle => 'Нельзя уменьшить вместимость';

  @override
  String eventEditCapacityMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сейчас записались $count человека. Укажите $count или больше.',
      many: 'Сейчас записались $count человек. Укажите $count или больше.',
      few: 'Сейчас записались $count человека. Укажите $count или больше.',
      one: 'Сейчас записался $count человек. Укажите $count или больше.',
    );
    return '$_temp0';
  }

  @override
  String eventEditorErrorCapacityJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Записались $count человека — не меньше $count',
      many: 'Записались $count человек — не меньше $count',
      few: 'Записались $count человека — не меньше $count',
      one: 'Записался $count человек — не меньше $count',
    );
    return '$_temp0';
  }

  @override
  String get eventEditRestrictionLockedLabel => 'Ограничение';

  @override
  String get eventEditRestrictionLockedValue => 'Без ограничений';

  @override
  String get eventEditRestrictionLockedHelper =>
      'Нельзя добавить после записи участников. Отмените встречу и создайте новую.';

  @override
  String get eventEditorTitlePlaceholder => 'Название встречи';

  @override
  String get eventEditorCategoryMissing => 'Категория не выбрана';

  @override
  String get eventEditorTypeMissing => 'Тип не выбран';

  @override
  String eventEditorErrorMin(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'Минимум $min символа',
      many: 'Минимум $min символов',
      few: 'Минимум $min символа',
      one: 'Минимум $min символ',
    );
    return '$_temp0';
  }

  @override
  String get eventEditorErrorCategory => 'Выберите категорию';

  @override
  String get eventEditorErrorType => 'Выберите тип';

  @override
  String get eventEditorTypeLocked =>
      'Тип встречи нельзя изменить после публикации';

  @override
  String get eventEditorWhenPlaceholder => 'Когда встречаемся';

  @override
  String get eventEditorWherePlaceholder => 'Где встречаемся';

  @override
  String get eventEditorPeoplePlaceholder =>
      'Сколько человек и как записываться';

  @override
  String get eventEditorExtrasPlaceholder => 'Ограничение, уровень, снаряжение';

  @override
  String get eventEditorErrorWhen => 'Укажите дату и время';

  @override
  String get eventEditorErrorWhere => 'Выберите место или введите адрес';

  @override
  String eventEditorWhenValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String eventEditorPeopleValue(int count, String policy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До $count человек',
      one: 'До $count человека',
    );
    return '$_temp0 · $policy';
  }

  @override
  String get eventEditorPolicyOpenShort => 'запись открытая';

  @override
  String get eventEditorPolicyApprovalShort => 'запись по заявке';

  @override
  String eventEditorExtrasEquipment(String equipment) {
    return 'Снаряжение: $equipment';
  }

  @override
  String eventEditorExtrasRestriction(String restriction) {
    return 'Ограничение: $restriction';
  }

  @override
  String eventEditorExtrasCost(int amount) {
    return 'Расходы вне Kezin: $amount ₸';
  }

  @override
  String get eventEditorAboutPlaceholder =>
      'Расскажите, чем займётесь и кому подойдёт встреча';

  @override
  String get eventEditorPhotosOptional => 'Необязательно · до 5 фото';

  @override
  String get eventEditorPhotosPrompt => 'Добавьте фото встречи';

  @override
  String get eventEditorPhotosChoose => 'Выбрать фото';

  @override
  String get eventEditorPhotosRequirements =>
      'До 5 фото · JPEG, PNG, HEIC · до 10 МБ';

  @override
  String get eventEditorSheetHeaderTitle => 'Название и тип';

  @override
  String get eventEditorTypeLabel => 'Тип встречи';

  @override
  String get eventEditorErrorTypeSheet => 'Выберите тип встречи';

  @override
  String get eventEditorTypeLockedSheet => 'Нельзя изменить после публикации';

  @override
  String get eventEditorCategoryMore => 'Ещё';

  @override
  String get eventEditorStart => 'Начало';

  @override
  String get eventEditorEnd => 'Конец';

  @override
  String get eventEditorDateLabel => 'Дата';

  @override
  String get eventEditorTimeLabel => 'Время';

  @override
  String get eventEditorDatePlaceholder => 'ДД.ММ';

  @override
  String get eventEditorTimePlaceholder => 'ЧЧ:ММ';

  @override
  String get eventEditorDateExample => 'Например, 14.12';

  @override
  String get eventEditorEndAfterStart => 'Подставим после начала';

  @override
  String get eventEditorSameDay => 'Тот же день';

  @override
  String eventEditorToday(String date) {
    return 'Сегодня, $date';
  }

  @override
  String get eventEditorWhenCaption =>
      'Время Алматы · дату и время можно ввести с клавиатуры или выбрать по значку';

  @override
  String get eventEditorSoonTitle => 'Встреча начнётся меньше чем через час';

  @override
  String get eventEditorSoonMessage =>
      'Напоминание за 24 часа участникам не придёт. Опубликовать всё равно можно.';

  @override
  String eventEditorPlaceClosedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'в понедельник',
        'tue': 'во вторник',
        'wed': 'в среду',
        'thu': 'в четверг',
        'fri': 'в пятницу',
        'sat': 'в субботу',
        'other': 'в воскресенье',
      },
    );
    return '$place $_temp0 работает $hours, встреча в $time. Опубликовать можно, если договорились с заведением.';
  }

  @override
  String eventEditorPlaceClosedDayMessage(String place, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'в понедельник',
        'tue': 'во вторник',
        'wed': 'в среду',
        'thu': 'в четверг',
        'fri': 'в пятницу',
        'sat': 'в субботу',
        'other': 'в воскресенье',
      },
    );
    return '$place $_temp0 не работает. Опубликовать можно, если договорились с заведением.';
  }

  @override
  String get eventEditorHoursChangedTitle => 'Часы места изменились';

  @override
  String eventEditorHoursChangedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'в понедельник',
        'tue': 'во вторник',
        'wed': 'в среду',
        'thu': 'в четверг',
        'fri': 'в пятницу',
        'sat': 'в субботу',
        'other': 'в воскресенье',
      },
    );
    return '$place теперь работает $_temp0 $hours, ваша встреча в $time. Адрес сохранён — измените время или место.';
  }

  @override
  String eventEditorHoursChangedDayMessage(String place, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'в понедельник',
        'tue': 'во вторник',
        'wed': 'в среду',
        'thu': 'в четверг',
        'fri': 'в пятницу',
        'sat': 'в субботу',
        'other': 'в воскресенье',
      },
    );
    return '$place теперь $_temp0 не работает. Адрес сохранён — измените время или место.';
  }

  @override
  String get eventEditorDatePickerTitle => 'Выберите дату';

  @override
  String get eventEditorDatePickerConfirm => 'Выбрать дату';

  @override
  String get eventEditorJoinOpenUnavailable => 'Недоступно для встреч на двоих';

  @override
  String get eventEditorJoinAdjustedTitle => 'Запись только по заявке';

  @override
  String get eventEditorLanguagesHelper =>
      'Подставили язык приложения — можно изменить';

  @override
  String get eventEditorErrorLanguages => 'Выберите хотя бы один язык';

  @override
  String get eventEditorWhereHint => 'Популярные места Алматы или любой адрес';

  @override
  String get eventEditorWherePopular => 'Выбрать из популярных мест';

  @override
  String get eventEditorWhereAddress => 'Ввести адрес';

  @override
  String get eventEditorWhereChange => 'Изменить место';

  @override
  String get eventEditorMeetingPointPlaceholder => 'Например, парковка у Медеу';

  @override
  String get eventEditorMeetingPointHelper =>
      'Необязательно. Где собираемся перед началом';

  @override
  String get eventEditorPhotosAltPlaceholder =>
      'Например: группа у ручья на тропе';

  @override
  String eventEditorPhotoName(int index) {
    return 'Фото $index';
  }

  @override
  String eventEditorPhotoSize(String size) {
    return '$size МБ';
  }

  @override
  String get eventEditorPhotoUploadingStatus => 'Загружаем…';

  @override
  String get eventEditorPhotoFailedStatus => 'Не удалось загрузить — повторите';

  @override
  String get eventEditorPhotoFailedMessage => 'Не удалось загрузить вложение';

  @override
  String get eventEditorPhotoMenuTitle => 'Фото встречи';

  @override
  String get eventEditorPhotoTake => 'Сделать фото';

  @override
  String get eventEditorPhotoGallery => 'Выбрать из галереи';

  @override
  String get eventEditorPhotoDelete => 'Удалить фото';

  @override
  String get eventEditorCameraAccessTitle => 'Разрешить Kezin доступ к камере?';

  @override
  String get eventEditorCameraAccessMessage =>
      'Камера нужна, чтобы сфотографировать место для встречи.';

  @override
  String get eventEditorPhotosAccessTitle => 'Разрешить Kezin доступ к фото?';

  @override
  String get eventEditorPhotosAccessMessage =>
      'Фото нужны, чтобы добавить их к встрече. Kezin видит только выбранные фото.';

  @override
  String get eventEditorAllow => 'Разрешить';

  @override
  String get eventEditorNotNow => 'Не сейчас';

  @override
  String get eventEditorCameraDenied => 'Нет доступа к камере';

  @override
  String get eventEditorPhotosDenied => 'Нет доступа к фото';

  @override
  String get eventEditorAccessDeniedMessage =>
      'Разрешите доступ в настройках устройства. Черновик сохранён.';

  @override
  String get eventEditorOpenSettings => 'Открыть настройки';

  @override
  String get eventEditorRestrictionWho => 'Кто может записаться';

  @override
  String get eventEditorRestrictionWomen => 'Только для женщин';

  @override
  String get eventEditorRestrictionMen => 'Только для мужчин';

  @override
  String get eventEditorRestrictionAge => 'По возрасту';

  @override
  String eventEditorRestrictionAgeRange(int min, int max) {
    return 'От $min до $max лет';
  }

  @override
  String eventEditorRestrictionAgeFrom(int min) {
    return 'От $min лет';
  }

  @override
  String get eventEditorEquipmentHelper => 'Что взять с собой';

  @override
  String get eventEditorCostCheckbox => 'Расходы вне Kezin';

  @override
  String get eventEditorCostDescription =>
      'Например, билеты или аренда. Kezin ничего не списывает';

  @override
  String get eventEditorCostAmountLabel => 'Сумма, ₸';

  @override
  String get eventEditorCostAmountHelper => 'С человека';

  @override
  String get eventEditorErrorCostAmount => 'Укажите сумму';

  @override
  String get eventEditorCostCoversLabel => 'Что покрывает';

  @override
  String get eventEditorCostCoversPlaceholder =>
      'Например: вход в парк и трансфер';

  @override
  String get eventEditorErrorCostCovers => 'Укажите, что входит в сумму';

  @override
  String get eventEditorCostHowPaidLabel => 'Как оплачивается';

  @override
  String get eventEditorCostHowPaidOnSite => 'На месте организатору';

  @override
  String get eventEditorCostHowPaidTransfer => 'Переводом организатору';

  @override
  String get eventEditorCostHowPaidVenue => 'На месте, каждый за себя';

  @override
  String get eventEditorCostNotice =>
      'Расходы показываются на карточке встречи. Оплата проходит вне Kezin.';

  @override
  String get eventEditorRuleText =>
      'Правило P19 Правил сообщества: встречи с сексуальной целью и для знакомств запрещены. Название и описание встречи не должны к ним приглашать.';

  @override
  String get eventEditorRuleClose => 'Понятно';

  @override
  String get eventEditorCategoriesTitle => 'Категория';

  @override
  String get pendingActionCreateEvent => 'создание встречи';

  @override
  String get eventActionEditDescription => 'Название, время, место и описание';

  @override
  String get eventActionDuplicateDescription =>
      'Новая встреча с теми же данными';

  @override
  String get eventActionInviteLinkDescription =>
      'Создать, скопировать или отозвать';

  @override
  String get eventCancelActionDescription => 'Участники получат уведомление';

  @override
  String get eventRequestsTab => 'Заявки';

  @override
  String get eventRosterTab => 'Участники';

  @override
  String get eventWaitlistTab => 'Ожидание';
}
