// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminComplianceLocalizationsRu extends AdminComplianceLocalizations {
  AdminComplianceLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get complianceBack => 'Назад';

  @override
  String get complianceRetry => 'Повторить';

  @override
  String get complianceRefresh => 'Обновить';

  @override
  String get complianceClose => 'Закрыть';

  @override
  String get complianceLoading => 'Загрузка';

  @override
  String get complianceNone => 'Нет';

  @override
  String get complianceOfflineTitle => 'Нет соединения';

  @override
  String get complianceOfflineDescription =>
      'Проверьте подключение и повторите попытку.';

  @override
  String get complianceErrorTitle => 'Не удалось загрузить';

  @override
  String get complianceErrorDescription =>
      'Что-то пошло не так. Повторите попытку чуть позже.';

  @override
  String get complianceErrorForbidden =>
      'Эта страница недоступна для вашей роли.';

  @override
  String get complianceErrorValidation =>
      'Фильтры заполнены неверно. Исправьте их и примените снова.';

  @override
  String get complianceErrorEntryNotFound => 'Эта запись больше не существует.';

  @override
  String get complianceActorSystem => 'Система';

  @override
  String get complianceActorEmergency => 'Аварийный администратор';

  @override
  String get complianceActorUnknown => 'Неизвестный исполнитель';

  @override
  String get complianceRoleSuperAdmin => 'Суперадминистратор';

  @override
  String get complianceRoleAdmin => 'Администратор';

  @override
  String get complianceRoleModerator => 'Модератор';

  @override
  String get complianceRoleSupport => 'Поддержка';

  @override
  String get complianceFiltersTitle => 'Фильтры';

  @override
  String get complianceFiltersActive => 'Фильтры (включены)';

  @override
  String get complianceFilterApply => 'Применить';

  @override
  String get complianceFilterReset => 'Сбросить';

  @override
  String get complianceFilterFrom => 'С даты';

  @override
  String get complianceFilterTo => 'По дату';

  @override
  String get complianceFilterSelect => 'Выбрать';

  @override
  String get complianceFilterRangeError =>
      'Дата окончания не может быть раньше даты начала.';

  @override
  String get complianceFilterIdError =>
      'Введите корректный идентификатор (UUID).';

  @override
  String get complianceFilterIdHelper => 'Идентификатор (UUID).';

  @override
  String compliancePagination(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String get complianceHomeTitle =>
      'Журналы, юридические документы и настройки';

  @override
  String get complianceHomeDescription =>
      'Читайте журналы и поддерживайте в актуальном состоянии юридические документы и настройки приложения. То, что ваша роль не может менять, доступно только для чтения.';

  @override
  String complianceHomeOpenSemantics(String title) {
    return 'Открыть: $title';
  }

  @override
  String get complianceEntryActionLog => 'Журнал действий';

  @override
  String get complianceEntryActionLogDescription =>
      'Все действия сотрудников и системы, сначала новые.';

  @override
  String get complianceEntryAccessLog => 'Журнал доступа';

  @override
  String get complianceEntryAccessLogDescription =>
      'Каждый просмотр полного профиля или дела, выгрузка и удаление.';

  @override
  String get actionLogTitle => 'Журнал действий';

  @override
  String get actionLogDescription =>
      'Сначала новые. Откройте строку, чтобы увидеть подробности.';

  @override
  String get actionLogImmutableTitle => 'Записи нельзя изменить или удалить';

  @override
  String get actionLogImmutableMessage =>
      'Каждая запись связана с предыдущей, поэтому журнал можно только пополнять.';

  @override
  String get actionLogTableLabel => 'Записи журнала действий';

  @override
  String get actionLogEmptyTitle => 'Записей пока нет';

  @override
  String get actionLogEmptyDescription =>
      'Здесь появятся действия сотрудников.';

  @override
  String get actionLogEmptyFilteredTitle => 'По фильтрам ничего не найдено';

  @override
  String get actionLogEmptyFilteredDescription =>
      'Измените или сбросьте фильтры.';

  @override
  String get actionLogColumnTime => 'Время';

  @override
  String get actionLogColumnActor => 'Исполнитель';

  @override
  String get actionLogColumnSession => 'Сессия';

  @override
  String get actionLogColumnAction => 'Действие';

  @override
  String get actionLogColumnModule => 'Модуль';

  @override
  String get actionLogColumnObject => 'Объект';

  @override
  String get actionLogColumnActions => 'Действия';

  @override
  String get actionLogOpen => 'Подробности';

  @override
  String actionLogOpenSemantics(String action) {
    return 'Подробности: $action';
  }

  @override
  String get actionLogFiltersSubtitle =>
      'Сузьте журнал по исполнителю, объекту, делу или времени.';

  @override
  String get actionLogFilterActor => 'Исполнитель';

  @override
  String get actionLogFilterAction => 'Действие';

  @override
  String get actionLogFilterActionHelper =>
      'Часть кода, например reports.case.';

  @override
  String get actionLogFilterModule => 'Модуль';

  @override
  String get actionLogFilterObjectType => 'Тип объекта';

  @override
  String get actionLogFilterObjectId => 'Объект';

  @override
  String get actionLogFilterCase => 'Дело';

  @override
  String get actionLogFilterEmergency => 'Только аварийный администратор';

  @override
  String get actionLogFilterEmergencyDescription =>
      'Показывает все действия аварийной учётной записи администратора.';

  @override
  String get actionLogEntryTitle => 'Запись журнала действий';

  @override
  String get actionLogEntryDescription =>
      'Запись в том виде, в каком её сохранил сервер. Изменить её нельзя.';

  @override
  String get actionLogFactObjectId => 'Идентификатор объекта';

  @override
  String get actionLogFactCase => 'Дело';

  @override
  String get actionLogFactRule => 'Правило';

  @override
  String get actionLogFactReason => 'Причина';

  @override
  String get actionLogFactEvidence => 'Доказательство';

  @override
  String get actionLogFactAuthorityOrder => 'Требование органа';

  @override
  String get actionLogFactRequest => 'Запрос';

  @override
  String get actionLogDetailsTitle => 'Записанные сведения';

  @override
  String get actionLogChainHashTitle => 'Хеш цепочки';

  @override
  String actionLogChainHashSemantics(String hash) {
    return 'Хеш цепочки $hash';
  }

  @override
  String get accessLogTitle => 'Журнал доступа';

  @override
  String get accessLogDescription =>
      'Кто смотрел или выгружал персональные данные, когда и зачем.';

  @override
  String get accessLogNoticeTitle => 'Записи удаляются через 12 месяцев';

  @override
  String get accessLogNoticeMessage =>
      'Само чтение этого журнала тоже записывается. Записи нельзя изменить или удалить.';

  @override
  String get accessLogTableLabel => 'Записи журнала доступа';

  @override
  String get accessLogEmptyTitle => 'Записей пока нет';

  @override
  String get accessLogEmptyDescription =>
      'Здесь появятся просмотры и выгрузки персональных данных.';

  @override
  String get accessLogEmptyFilteredTitle => 'По фильтрам ничего не найдено';

  @override
  String get accessLogColumnTime => 'Время';

  @override
  String get accessLogColumnActor => 'Исполнитель';

  @override
  String get accessLogColumnKind => 'Доступ';

  @override
  String get accessLogColumnObject => 'Объект';

  @override
  String get accessLogColumnReason => 'Причина';

  @override
  String get accessLogColumnRemoved => 'Будет удалена';

  @override
  String get accessLogFiltersSubtitle =>
      'Сузьте журнал по исполнителю, виду, объекту или времени.';

  @override
  String get accessLogFilterKind => 'Вид доступа';

  @override
  String get accessKindProfileView => 'Просмотр полного профиля';

  @override
  String get accessKindCaseView => 'Просмотр дела';

  @override
  String get accessKindEventView => 'Просмотр мероприятия';

  @override
  String get accessKindBlocksView => 'Просмотр блокировок';

  @override
  String get accessKindInvitationFileView => 'Просмотр досье приглашений';

  @override
  String get accessKindPhoneSearch => 'Поиск по телефону';

  @override
  String get accessKindDataExport => 'Выгрузка данных';

  @override
  String get accessKindDeletion => 'Удаление';

  @override
  String get accessKindCsvExport => 'Выгрузка CSV';

  @override
  String get accessKindAccessLogView => 'Просмотр журнала доступа';

  @override
  String get accessKindUnknown => 'Другой доступ';

  @override
  String get complianceHomeEmptyTitle => 'Пока нечего открывать';

  @override
  String get complianceHomeEmptyDescription =>
      'Здесь появятся страницы этого раздела, доступные вашей роли.';

  @override
  String get actionLogSessionEmergency => 'Аварийная';

  @override
  String get complianceEntryIncidents => 'Инциденты безопасности';

  @override
  String get complianceEntryIncidentsDescription =>
      'Зарегистрируйте инцидент и следите за временем на уведомление уполномоченного органа.';

  @override
  String get incidentsTitle => 'Инциденты безопасности';

  @override
  String get incidentsDescription =>
      'Инциденты с персональными данными и срок уведомления уполномоченного органа: один рабочий день с момента обнаружения.';

  @override
  String get incidentsTableLabel => 'Инциденты безопасности';

  @override
  String get incidentsEmptyTitle => 'Инцидентов нет';

  @override
  String get incidentsEmptyDescription =>
      'Ни один инцидент ещё не зарегистрирован.';

  @override
  String get incidentsEmptyFilteredTitle => 'Нет инцидентов с таким статусом';

  @override
  String get incidentsEmptyFilteredDescription => 'Выберите другой статус.';

  @override
  String get incidentsRegister => 'Зарегистрировать инцидент';

  @override
  String get incidentsFilterAll => 'Все';

  @override
  String get incidentsColumnNumber => 'Номер';

  @override
  String get incidentsColumnTitle => 'Название';

  @override
  String get incidentsColumnStatus => 'Статус';

  @override
  String get incidentsColumnDiscovered => 'Обнаружен';

  @override
  String get incidentsColumnDeadline => 'Срок для органа';

  @override
  String get incidentsColumnActions => 'Действия';

  @override
  String get incidentsOpen => 'Открыть';

  @override
  String incidentsOpenSemantics(String number) {
    return 'Открыть инцидент $number';
  }

  @override
  String get incidentsOverdue => 'Просрочен';

  @override
  String get incidentsImmutableTitle => 'Записи инцидентов нельзя изменить';

  @override
  String get incidentsImmutableMessage =>
      'Каждое изменение — новая запись в журнале шагов. Инцидент нельзя ни редактировать, ни удалить.';

  @override
  String get incidentStatusOpen => 'Открыт';

  @override
  String get incidentStatusContained => 'Локализован';

  @override
  String get incidentStatusAuthorityNotified => 'Орган уведомлён';

  @override
  String get incidentStatusUsersNotified => 'Пользователи уведомлены';

  @override
  String get incidentStatusRemediated => 'Устранён';

  @override
  String get incidentStatusClosed => 'Закрыт';

  @override
  String get incidentClassificationUndetermined => 'Ещё не оценён';

  @override
  String get incidentClassificationPersonalDataBreach =>
      'Нарушение защиты персональных данных';

  @override
  String get incidentClassificationNotBreach =>
      'Не нарушение защиты персональных данных';

  @override
  String incidentRegisteredMessage(String number, String deadline) {
    return 'Инцидент $number зарегистрирован. Срок для органа: $deadline.';
  }

  @override
  String get incidentErrorFutureDiscovery =>
      'Время обнаружения не может быть в будущем.';

  @override
  String get incidentErrorNotFound => 'Этого инцидента больше нет.';

  @override
  String get incidentErrorValidation =>
      'Проверьте форму: часть значений не заполнена или слишком длинная.';

  @override
  String get incidentErrorTitle => 'Не удалось зарегистрировать';

  @override
  String get incidentRegisterTitle => 'Регистрация инцидента';

  @override
  String get incidentRegisterDescription =>
      'Запишите то, что известно сейчас. Время на уведомление уполномоченного органа считается с момента обнаружения.';

  @override
  String get incidentRegisterSubmit => 'Зарегистрировать';

  @override
  String get incidentRegisterCancel => 'Отмена';

  @override
  String get incidentRegisterConfirm => 'Подтвердить';

  @override
  String get incidentFieldTitle => 'Название';

  @override
  String get incidentFieldTitleHelper =>
      'Короткое название, от 3 до 200 символов.';

  @override
  String get incidentFieldDescription => 'Описание';

  @override
  String get incidentFieldDescriptionHelper =>
      'Что произошло, от 10 до 4000 символов.';

  @override
  String get incidentFieldDiscoveredDate => 'Дата обнаружения';

  @override
  String get incidentFieldDiscoveredTime => 'Время обнаружения';

  @override
  String get incidentFieldResponsible => 'Ответственное лицо';

  @override
  String get incidentFieldSystems => 'Системы';

  @override
  String get incidentFieldSystemsHelper => 'Затронутые системы через запятую.';

  @override
  String get incidentFieldCategories => 'Категории данных';

  @override
  String get incidentFieldCategoriesHelper =>
      'Например, e-mail, номер телефона. Через запятую.';

  @override
  String get incidentFieldSubjects => 'Примерное число людей';

  @override
  String get incidentFieldSubjectsHelper =>
      'Оставьте пустым, если пока неизвестно.';

  @override
  String get incidentFieldConsequences => 'Возможные последствия';

  @override
  String get incidentFieldErrorTitle => 'Введите от 3 до 200 символов.';

  @override
  String get incidentFieldErrorDescription => 'Введите от 10 до 4000 символов.';

  @override
  String get incidentFieldErrorResponsible => 'Введите от 2 до 200 символов.';

  @override
  String get incidentFieldErrorSystems =>
      'Укажите хотя бы одну систему, до 100 символов каждая.';

  @override
  String get incidentFieldErrorCategories =>
      'Каждая категория — до 100 символов.';

  @override
  String get incidentFieldErrorSubjects => 'Введите целое число, 0 или больше.';

  @override
  String get incidentFieldErrorConsequences =>
      'Введите не более 4000 символов.';

  @override
  String get incidentFieldErrorDiscovered =>
      'Время обнаружения не может быть в будущем.';

  @override
  String incidentScreenTitle(String number) {
    return 'Инцидент $number';
  }

  @override
  String get incidentFactStatus => 'Статус';

  @override
  String get incidentFactClassification => 'Оценка';

  @override
  String get incidentFactDiscovered => 'Обнаружен';

  @override
  String get incidentFactRegistered => 'Зарегистрирован';

  @override
  String get incidentFactRegisteredBy => 'Зарегистрировал';

  @override
  String get incidentFactResponsible => 'Ответственное лицо';

  @override
  String get incidentFactSystems => 'Системы';

  @override
  String get incidentFactCategories => 'Категории данных';

  @override
  String get incidentFactSubjects => 'Примерное число людей';

  @override
  String get incidentFactConsequences => 'Возможные последствия';

  @override
  String get incidentFactDescription => 'Описание';

  @override
  String get incidentFactAuthorityDeadline => 'Срок для органа';

  @override
  String get incidentFactAuthorityNotified => 'Орган уведомлён';

  @override
  String get incidentFactUsersNotified => 'Пользователи уведомлены';

  @override
  String get incidentFactAlert => 'Оповещение о 75 % времени';

  @override
  String get incidentFactNotYet => 'Ещё нет';

  @override
  String get incidentDeadlineOverdueTitle => 'Срок уведомления органа истёк';

  @override
  String incidentDeadlineOverdueMessage(String deadline) {
    return 'Уведомите уполномоченный орган сейчас и запишите шаг. Срок был $deadline.';
  }

  @override
  String get incidentDeadlineAlertTitle => 'Прошло более 75 % времени';

  @override
  String incidentDeadlineAlertMessage(String deadline) {
    return 'Уполномоченный орган ещё не уведомлён. Срок: $deadline.';
  }

  @override
  String get incidentLoading => 'Загрузка инцидента';
}
