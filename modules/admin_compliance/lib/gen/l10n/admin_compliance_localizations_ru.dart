// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminComplianceLocalizationsRu extends AdminComplianceLocalizations {
  AdminComplianceLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get complianceRetry => 'Повторить';

  @override
  String get complianceRefresh => 'Обновить';

  @override
  String get complianceClose => 'Закрыть';

  @override
  String get complianceLoading => 'Загрузка';

  @override
  String get complianceNone => '—';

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
      'Полный код, например reports.case.replied.';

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
  String get complianceEntryLegal => 'Юридические документы';

  @override
  String get complianceEntryLegalDescription =>
      'Версии условий, политик и согласий на казахском, русском и английском языках.';

  @override
  String get legalTitle => 'Юридические документы';

  @override
  String get legalDescription =>
      'Все версии всех документов. Откройте версию, чтобы написать тексты, объявить её или опубликовать.';

  @override
  String get legalDescriptionReadOnly =>
      'Все версии всех документов. Ваша роль может их читать, но не менять.';

  @override
  String get legalTableLabel => 'Версии юридических документов';

  @override
  String get legalEmptyTitle => 'Версий пока нет';

  @override
  String get legalEmptyDescription =>
      'Создайте черновик, чтобы начать документ.';

  @override
  String get legalEmptyFilteredTitle => 'По фильтрам ничего не найдено';

  @override
  String get legalNewVersion => 'Новая версия';

  @override
  String get legalFilterType => 'Документ';

  @override
  String get legalFilterStatus => 'Состояние';

  @override
  String get legalColumnType => 'Документ';

  @override
  String get legalColumnVersion => 'Версия';

  @override
  String get legalColumnState => 'Состояние';

  @override
  String get legalColumnEffective => 'Вступает в силу';

  @override
  String get legalColumnConsent => 'Новое согласие';

  @override
  String get legalColumnLanguages => 'Тексты';

  @override
  String get legalConsentAsked => 'Пользователей спросят';

  @override
  String get legalConsentNotAsked => 'Не спрашивается';

  @override
  String get legalTypeTermsOfService => 'Пользовательское соглашение';

  @override
  String get legalTypePrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get legalTypePersonalDataConsent =>
      'Согласие на обработку персональных данных';

  @override
  String get legalTypeConsentC2Location => 'Согласие на геолокацию';

  @override
  String get legalTypeConsentC5Marketing => 'Согласие на рассылки';

  @override
  String get legalTypeCommunityRules => 'Правила сообщества';

  @override
  String get legalTypeOrganizerTerms => 'Условия для организаторов';

  @override
  String get legalTypeModerationPolicy => 'Политика модерации';

  @override
  String get legalStatusDraft => 'Черновик';

  @override
  String get legalStatusAnnounced => 'Объявлена';

  @override
  String get legalStatusEffective => 'Действует';

  @override
  String get legalStatusSuperseded => 'Заменена';

  @override
  String get legalLanguageKk => 'Казахский (KK)';

  @override
  String get legalLanguageRu => 'Русский (RU)';

  @override
  String get legalLanguageEn => 'Английский (EN)';

  @override
  String get legalLanguageSwitch => 'Язык текста';

  @override
  String get legalErrorTitle => 'Не удалось сохранить';

  @override
  String get legalErrorVersionExists =>
      'Такая версия документа уже существует.';

  @override
  String get legalErrorVersionNotIncreasing =>
      'Версия должна быть больше всех существующих версий документа.';

  @override
  String get legalErrorTextsMissing =>
      'Сначала напишите тексты на казахском и русском языках.';

  @override
  String get legalErrorNoticeTooShort =>
      'Версия должна вступать в силу не раньше чем через 10 календарных дней.';

  @override
  String get legalErrorAlreadyAnnounced =>
      'Другая версия этого документа уже объявлена.';

  @override
  String get legalErrorNotDraft =>
      'Изменять можно только черновик. Страница показывает текущее состояние.';

  @override
  String get legalErrorNotFirstVersion =>
      'Сразу опубликовать можно только первую версию документа. Объявите эту версию.';

  @override
  String get legalErrorNotFound => 'Эта версия больше не существует.';

  @override
  String get legalNotFoundTitle => 'Версия не найдена';

  @override
  String get legalNotFoundDescription =>
      'По этому адресу нет версии правового документа.';

  @override
  String get legalNotFoundBack => 'К документам';

  @override
  String get legalErrorValidation =>
      'Некоторые поля заполнены неверно. Исправьте их и повторите попытку.';

  @override
  String get legalCreateTitle => 'Новая версия';

  @override
  String get legalCreateDescription =>
      'Создаёт черновик. Затем напишите его тексты.';

  @override
  String get legalCreateAction => 'Создать черновик';

  @override
  String get legalCancel => 'Отмена';

  @override
  String get legalCreateTypeError => 'Выберите документ.';

  @override
  String get legalCreateVersionLabel => 'Версия';

  @override
  String get legalCreateVersionHelper =>
      'Мажорная и минорная части, например 1.1. Версия должна быть больше всех существующих.';

  @override
  String get legalCreateVersionError =>
      'Введите версию в виде двух чисел, например 1.1.';

  @override
  String get legalReconsentLabel => 'Запросить у пользователей новое согласие';

  @override
  String get legalReconsentDescription =>
      'Выбирайте при существенном изменении: пользователей спросят при следующем запуске или входе.';

  @override
  String legalVersionHeading(String type, String version) {
    return '$type $version';
  }

  @override
  String get legalFactAnnounced => 'Объявлена';

  @override
  String get legalFactEffective => 'Вступает в силу';

  @override
  String get legalFactSuperseded => 'Заменена';

  @override
  String get legalAuthoritativeTitle => 'Казахский и русский тексты — основные';

  @override
  String get legalAuthoritativeMessage =>
      'Английский текст — вспомогательный перевод.';

  @override
  String get legalTextsMissingTitle => 'Не хватает текстов';

  @override
  String get legalTextsMissingMessage =>
      'Напишите тексты на казахском и русском языках, прежде чем объявлять или публиковать эту версию.';

  @override
  String get legalTextTitle => 'Заголовок';

  @override
  String get legalTextSummary => 'Краткое изложение основных условий';

  @override
  String get legalTextSummaryHelper =>
      'Что пользователи видят до открытия полного текста.';

  @override
  String get legalTextBody => 'Полный текст';

  @override
  String get legalTextBodyHelper => 'Markdown.';

  @override
  String get legalTextRequired => 'Это поле обязательно.';

  @override
  String legalTextSave(String language) {
    return 'Сохранить текст ($language)';
  }

  @override
  String get legalTextSaved => 'Текст сохранён.';

  @override
  String get legalTextMissing => 'Текста на этом языке пока нет.';

  @override
  String legalAnnounceTitle(String type, String version) {
    return 'Объявить: $type $version';
  }

  @override
  String get legalAnnounceDescription =>
      'Пользователи получат уведомление. Версия вступит в силу в выбранный день, не раньше чем через 10 календарных дней.';

  @override
  String get legalAnnounceAction => 'Объявить';

  @override
  String get legalAnnounceDateLabel => 'Дата вступления в силу';

  @override
  String get legalAnnounceDateHelper =>
      'Не раньше чем через 10 календарных дней.';

  @override
  String get legalAnnounceDateError =>
      'Выберите дату не раньше чем через 10 календарных дней.';

  @override
  String legalPublishTitle(String type, String version) {
    return 'Опубликовать сейчас: $type $version';
  }

  @override
  String get legalPublishDescription =>
      'Это первая версия документа, поэтому она вступит в силу сразу. Отменить это нельзя.';

  @override
  String get legalPublishAction => 'Опубликовать сейчас';

  @override
  String get complianceEntryAppConfig => 'Версии приложения';

  @override
  String get complianceEntryAppConfigDescription =>
      'Последняя и минимальная версия приложения по платформам.';

  @override
  String get appConfigUpdated => 'Обновлено';

  @override
  String get appConfigUrlError =>
      'Введите веб-адрес, который начинается с https:// или http://.';

  @override
  String get appConfigErrorVersionOrder =>
      'Минимальная версия не может быть выше последней.';

  @override
  String get appConfigErrorKeyUnknown => 'Такого параметра нет.';

  @override
  String get appConfigErrorValueType =>
      'Значение не подходит по типу этому параметру.';

  @override
  String get appConfigErrorValidation =>
      'Некоторые поля заполнены неверно. Исправьте их и повторите попытку.';

  @override
  String get appPlatformIos => 'iOS';

  @override
  String get appPlatformAndroid => 'Android';

  @override
  String get appPlatformWeb => 'Веб';

  @override
  String get appVersionsTitle => 'Версии приложения';

  @override
  String get appVersionsMandatoryTitle =>
      'Повышение минимальной версии делает обновление обязательным';

  @override
  String get appVersionsMandatoryMessage =>
      'Установки старше минимальной версии должны обновиться, прежде чем что-либо делать. Обновление до последней версии остаётся необязательным.';

  @override
  String get appVersionEdit => 'Изменить';

  @override
  String appVersionEditSemantics(String platform) {
    return 'Изменить версии: $platform';
  }

  @override
  String get appVersionLatest => 'Последняя версия';

  @override
  String get appVersionMinimum => 'Минимальная версия';

  @override
  String get appVersionStoreUrl => 'Адрес в магазине';

  @override
  String appVersionDialogTitle(String platform) {
    return 'Версии: $platform';
  }

  @override
  String get appVersionDialogDescription =>
      'Повышение минимальной версии делает обновление обязательным для более старых установок.';

  @override
  String get appVersionSave => 'Сохранить версии';

  @override
  String get appVersionFormatHelper => 'Три числа, например 1.4.0.';

  @override
  String get appVersionMinimumHelper =>
      'Три числа, например 1.2.0. Не выше последней версии.';

  @override
  String get appVersionFormatError =>
      'Введите версию в виде трёх чисел, например 1.4.0.';

  @override
  String get complianceEntryServerConfig => 'Параметры и рабочие дни';

  @override
  String get complianceEntryServerConfigDescription =>
      'Настраиваемые параметры сервера и календарь рабочих дней, по которому считаются сроки.';

  @override
  String get serverConfigTitle => 'Параметры и рабочие дни';

  @override
  String get serverConfigTabParameters => 'Параметры';

  @override
  String get serverConfigTabCalendar => 'Рабочие дни';

  @override
  String get parametersReviewTitle =>
      'Часть мероприятий всегда остаётся на проверке';

  @override
  String get parametersReviewMessage =>
      'Как бы ни был настроен пилотный режим, мероприятия на двоих, с ограничением по полу и с неоднозначным совпадением остаются на рассмотрении.';

  @override
  String get parametersTitle => 'Параметры сервера';

  @override
  String get parametersDescription =>
      'Измените значение, чтобы настроить сервер. Каждое изменение записывается вместе с причиной.';

  @override
  String get parametersDescriptionReadOnly =>
      'Ваша роль может читать параметры, но не менять их.';

  @override
  String get parametersTableLabel => 'Параметры сервера';

  @override
  String get parametersEmptyTitle => 'Параметров нет';

  @override
  String get parametersEmptyDescription =>
      'Параметры появятся здесь, когда модуль их добавит.';

  @override
  String get parametersColumnKey => 'Параметр';

  @override
  String get parametersColumnDescription => 'Для чего';

  @override
  String get parametersColumnValue => 'Значение';

  @override
  String get parameterOn => 'Включён';

  @override
  String get parameterOff => 'Выключен';

  @override
  String parameterEditSemantics(String key) {
    return 'Изменить $key';
  }

  @override
  String parameterDialogTitle(String key) {
    return 'Изменить $key';
  }

  @override
  String get parameterSave => 'Сохранить значение';

  @override
  String get parameterEnabled => 'Включён';

  @override
  String get parameterValue => 'Значение';

  @override
  String get parameterNumberError => 'Введите целое число.';

  @override
  String get parameterReason => 'Причина';

  @override
  String get parameterReasonHelper =>
      'От 5 до 1000 символов. Она сохраняется в журнале действий.';

  @override
  String get parameterReasonError => 'Напишите причину от 5 до 1000 символов.';

  @override
  String get calendarAppliesTitle => 'Изменение действует с этого момента';

  @override
  String get calendarAppliesMessage =>
      'Оно действует для сроков, рассчитанных после изменения. Уже сохранённые сроки не пересчитываются.';

  @override
  String get calendarTitle => 'Календарь рабочих дней';

  @override
  String get calendarDescription =>
      'Дни, отличающиеся от режима с понедельника по пятницу: праздники и перенесённые рабочие дни.';

  @override
  String get calendarTableLabel => 'Календарь рабочих дней';

  @override
  String get calendarEmptyTitle => 'Отмеченных дней нет';

  @override
  String get calendarEmptyDescription =>
      'Все дни идут по режиму с понедельника по пятницу.';

  @override
  String get calendarColumnDay => 'День';

  @override
  String get calendarColumnState => 'Вид дня';

  @override
  String get calendarColumnNote => 'Примечание';

  @override
  String get calendarWorking => 'Рабочий день';

  @override
  String get calendarNonWorking => 'Нерабочий день';

  @override
  String get calendarMarkDay => 'Отметить день';

  @override
  String calendarEditSemantics(String day) {
    return 'Изменить $day';
  }

  @override
  String get calendarDialogTitle => 'Отметить день';

  @override
  String get calendarSave => 'Сохранить день';

  @override
  String get calendarDayError => 'Введите дату.';

  @override
  String get calendarNoteError => 'Примечание может содержать до 200 символов.';

  @override
  String get complianceEntryIncidents => 'Инциденты защиты данных';

  @override
  String get complianceEntryIncidentsDescription =>
      'Зарегистрируйте инцидент и следите за временем на уведомление уполномоченного органа.';

  @override
  String get incidentsTitle => 'Инциденты защиты данных';

  @override
  String get incidentsDescription =>
      'Инциденты с персональными данными и срок уведомления уполномоченного органа: один рабочий день с момента обнаружения.';

  @override
  String get incidentsTableLabel => 'Инциденты защиты данных';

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
  String get incidentNotFoundTitle => 'Инцидент не найден';

  @override
  String get incidentNotFoundDescription => 'По этому адресу нет инцидента.';

  @override
  String get incidentNotFoundBack => 'К инцидентам';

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

  @override
  String get incidentStepKindContain => 'Локализовать инцидент';

  @override
  String get incidentStepKindAssess => 'Оценить затронутые данные';

  @override
  String get incidentStepKindNotifyAuthority =>
      'Уведомить уполномоченный орган';

  @override
  String get incidentStepKindNotifyUsers =>
      'Уведомить затронутых пользователей';

  @override
  String get incidentStepKindRemediate => 'Устранить последствия';

  @override
  String get incidentStepKindDocument => 'Задокументировать';

  @override
  String get incidentStepKindNote => 'Заметка';

  @override
  String get incidentChecklistTitle => 'Чек-лист';

  @override
  String get incidentChecklistNotDone => 'Ещё не выполнено';

  @override
  String incidentChecklistDoneAt(String time) {
    return 'Выполнено $time';
  }

  @override
  String get incidentStepRecord => 'Записать шаг';

  @override
  String incidentStepRecordSemantics(String step) {
    return 'Записать шаг: $step';
  }

  @override
  String get incidentLogTitle => 'Журнал шагов';

  @override
  String get incidentLogDescription =>
      'Каждая запись хранится как была внесена. Добавьте заметку, чтобы дополнить или исправить прежнюю запись.';

  @override
  String get incidentLogDescriptionClosed =>
      'Каждая запись хранится как была внесена.';

  @override
  String get incidentLogEmpty => 'Ни один шаг ещё не записан.';

  @override
  String get incidentLogAddNote => 'Добавить заметку';

  @override
  String incidentLogEntry(String step, String time, String who) {
    return '$step, $time, $who';
  }

  @override
  String incidentLogEvidence(String reference) {
    return 'Подтверждение: $reference';
  }

  @override
  String incidentLogClassification(String value) {
    return 'Оценка: $value';
  }

  @override
  String incidentStepDialogTitle(String step) {
    return 'Запись шага: $step';
  }

  @override
  String get incidentStepDialogDescription =>
      'Запись попадёт в журнал со временем и подтверждением. Потом её нельзя изменить.';

  @override
  String get incidentNoteDialogTitle => 'Добавить заметку';

  @override
  String get incidentNoteDialogDescription =>
      'Заметка дополняет или исправляет прежнюю запись. Сама запись остаётся как была.';

  @override
  String get incidentStepDoneDate => 'Дата выполнения';

  @override
  String get incidentStepDoneTime => 'Время выполнения';

  @override
  String get incidentStepEvidence => 'Ссылка на подтверждение';

  @override
  String get incidentStepEvidenceHelper =>
      'Ссылка, номер заявки или имя файла, до 500 символов.';

  @override
  String get incidentStepNote => 'Заметка';

  @override
  String get incidentStepClassification => 'Оценка';

  @override
  String get incidentStepErrorClassification => 'Выберите оценку.';

  @override
  String get incidentStepErrorNote => 'Введите заметку, до 4000 символов.';

  @override
  String get incidentStepErrorEvidence => 'Введите не более 500 символов.';

  @override
  String get incidentStepSubmit => 'Сохранить запись';

  @override
  String get incidentStepCancel => 'Отмена';

  @override
  String get incidentStepConfirm => 'Подтвердить';

  @override
  String get incidentStepErrorTitle => 'Не удалось сохранить';

  @override
  String get incidentErrorStepOrder =>
      'Предыдущие шаги ещё не выполнены или этот шаг уже записан.';

  @override
  String get incidentErrorClassificationRequired =>
      'Выберите, затронуты ли персональные данные.';

  @override
  String get incidentErrorClosed => 'Инцидент закрыт, его нельзя изменить.';

  @override
  String get incidentErrorNoticeText =>
      'Введите текст уведомления на всех трёх языках.';

  @override
  String get incidentAuthorityNoticeButton => 'Уведомление для органа';

  @override
  String get incidentAuthorityNoticeTitle =>
      'Уведомление для уполномоченного органа';

  @override
  String get incidentAuthorityNoticeDescription =>
      'Заполнено по инциденту на русском и казахском. Отправьте его вне панели администратора, затем запишите шаг «Уведомить уполномоченный орган».';

  @override
  String incidentAuthorityNoticeOperator(String name, String contact) {
    return 'Оператор: $name, $contact';
  }

  @override
  String get incidentAuthorityNoticeRu => 'Русский';

  @override
  String get incidentAuthorityNoticeKk => 'Казахский';

  @override
  String get incidentAuthorityNoticeCopy => 'Копировать';

  @override
  String incidentAuthorityNoticeCopySemantics(String language) {
    return 'Копировать уведомление: $language';
  }

  @override
  String get incidentAuthorityNoticeCopied => 'Скопировано';

  @override
  String get incidentNotifyButton => 'Уведомить пользователей';

  @override
  String get incidentNotifyTitle => 'Уведомление пользователей';

  @override
  String get incidentNotifyDescription =>
      'Уведомление уходит в приложении и пушем, на языке каждого человека. Добавьте SMS, если нужно.';

  @override
  String get incidentNotifyAudienceLabel => 'Кто получит уведомление';

  @override
  String get incidentNotifyAudienceListed => 'Указанные пользователи';

  @override
  String get incidentNotifyAudienceAll => 'Все активные пользователи';

  @override
  String get incidentNotifyUserIds => 'Идентификаторы пользователей';

  @override
  String get incidentNotifyUserIdsHelper =>
      'По одному в строке или через запятую.';

  @override
  String get incidentNotifyUserIdsError =>
      'Введите хотя бы один корректный идентификатор (UUID).';

  @override
  String get incidentNotifySms => 'Также отправить по SMS';

  @override
  String get incidentNotifySmsHelper =>
      'Уведомление в приложении и пуш отправляются всегда.';

  @override
  String get incidentNotifyTextRu => 'Текст уведомления, русский';

  @override
  String get incidentNotifyTextKk => 'Текст уведомления, казахский';

  @override
  String get incidentNotifyTextEn => 'Текст уведомления, английский';

  @override
  String get incidentNotifyTextError => 'Введите от 1 до 1000 символов.';

  @override
  String get incidentNotifyReview => 'Проверить и отправить';

  @override
  String get incidentNotifyConfirmTitle => 'Отправить уведомление?';

  @override
  String incidentNotifyConfirmMessage(String audience, String channels) {
    return 'Уведомление сейчас уйдёт: $audience, каналы: $channels. Его нельзя отозвать.';
  }

  @override
  String incidentNotifyConfirmAudienceListed(int count) {
    return 'указанным пользователям: $count';
  }

  @override
  String get incidentNotifyConfirmAudienceAll => 'всем активным пользователям';

  @override
  String get incidentNotifyChannelsInAppPush => 'приложение и пуш';

  @override
  String get incidentNotifyChannelsWithSms => 'приложение, пуш и SMS';

  @override
  String get incidentNotifySend => 'Отправить';

  @override
  String get incidentNotifyBack => 'Назад';

  @override
  String get incidentNoticesTitle => 'Уведомления пользователям';

  @override
  String get incidentNoticesEmpty => 'Пользователям ещё ничего не отправлено.';

  @override
  String incidentNoticeLine(
    String time,
    String audience,
    int count,
    String channels,
    String who,
  ) {
    return '$time: $audience, получателей: $count, $channels, $who';
  }

  @override
  String get incidentNoticeAudienceListed => 'указанные пользователи';

  @override
  String get incidentNoticeAudienceAll => 'все активные пользователи';

  @override
  String get incidentChannelInApp => 'приложение';

  @override
  String get incidentChannelPush => 'пуш';

  @override
  String get incidentChannelSms => 'SMS';

  @override
  String get incidentChecklistDone => 'Выполнено';

  @override
  String get incidentCloseSection => 'Закрытие инцидента';

  @override
  String get incidentCloseSectionHint =>
      'Закройте его с причиной и исправлением. Закрытый инцидент нельзя открыть заново, изменить или удалить.';

  @override
  String get incidentCloseButton => 'Закрыть инцидент';

  @override
  String get incidentCloseTitle => 'Закрытие инцидента';

  @override
  String get incidentCloseDescription =>
      'Опишите причину и исправление. После закрытия инцидент нельзя открыть заново, изменить или удалить.';

  @override
  String get incidentCloseNotBreachNote =>
      'Оценка показала, что персональные данные не затронуты. Инцидент закроется как не нарушение защиты персональных данных, без уведомления уполномоченного органа.';

  @override
  String get incidentCloseRootCause => 'Первопричина';

  @override
  String get incidentCloseFix => 'Исправление';

  @override
  String get incidentCloseJustification =>
      'Почему это не нарушение защиты персональных данных';

  @override
  String get incidentCloseTextHelper => 'От 5 до 4000 символов.';

  @override
  String get incidentCloseTextError => 'Введите от 5 до 4000 символов.';

  @override
  String get incidentCloseSubmit => 'Закрыть инцидент';

  @override
  String get incidentCloseCancel => 'Отмена';

  @override
  String get incidentCloseErrorTitle => 'Не удалось закрыть';

  @override
  String incidentErrorStepsIncomplete(String steps) {
    return 'Инцидент пока нельзя закрыть. Не хватает: $steps.';
  }

  @override
  String get incidentErrorStepsIncompleteGeneric =>
      'Инцидент пока нельзя закрыть: не хватает шагов.';

  @override
  String get incidentClosedTitle => 'Инцидент закрыт';

  @override
  String incidentClosedMessage(String time, String who) {
    return 'Закрыт $time, закрыл: $who. Его нельзя открыть заново, изменить или удалить.';
  }

  @override
  String get incidentClosedSection => 'Запись о закрытии';

  @override
  String get incidentFactRootCause => 'Первопричина';

  @override
  String get incidentFactFix => 'Исправление';

  @override
  String get incidentFactJustification =>
      'Почему это не нарушение защиты персональных данных';

  @override
  String get incidentErrorDateTimeRequired => 'Укажите дату и время.';

  @override
  String get logActionAppConfigsCalendarDayUpdated => 'Изменён день календаря';

  @override
  String get logActionAppConfigsMaintenanceWindowUpdated =>
      'Изменено окно техработ';

  @override
  String get logActionAppConfigsParameterUpdated => 'Изменён параметр сервера';

  @override
  String get logActionAppConfigsVersionUpdated =>
      'Изменено правило версии приложения';

  @override
  String get logActionAttendancesRecordAdded => 'Добавлена запись о посещении';

  @override
  String get logActionAttendancesRecordRemoved => 'Удалена запись о посещении';

  @override
  String get logActionAuthStaffSignedIn => 'Вход сотрудника';

  @override
  String get logActionAuthStaffLocked =>
      'Учётная запись сотрудника заблокирована';

  @override
  String get logActionIncidentsIncidentCreate => 'Инцидент зарегистрирован';

  @override
  String get logActionIncidentsIncidentRecordStep => 'Записан шаг по инциденту';

  @override
  String get logActionIncidentsIncidentNotifyUsers =>
      'Пользователи уведомлены об инциденте';

  @override
  String get logActionIncidentsIncidentClose => 'Инцидент закрыт';

  @override
  String get logActionLegalDocumentsVersionCreated =>
      'Создана версия документа';

  @override
  String get logActionLegalDocumentsVersionTextUpdated =>
      'Сохранён текст документа';

  @override
  String get logActionLegalDocumentsVersionAnnounced =>
      'Объявлена версия документа';

  @override
  String get logActionLegalDocumentsVersionPublished =>
      'Опубликована версия документа';

  @override
  String get logActionMediaPlacePhotoReserved => 'Начата загрузка фото места';

  @override
  String get logActionMediaPlacePhotoCompleted => 'Фото места загружено';

  @override
  String get logActionNotificationsStaffAlertMarkRead =>
      'Оповещение отмечено прочитанным';

  @override
  String get logActionNotificationsStaffPushTokenRegister =>
      'Включены уведомления в браузере';

  @override
  String get logActionNotificationsStaffPushTokenDelete =>
      'Выключены уведомления в браузере';

  @override
  String get logActionPlacesPlaceCreate => 'Место добавлено';

  @override
  String get logActionPlacesPlaceUpdate => 'Место изменено';

  @override
  String get logActionPlacesPlaceArchive => 'Место перемещено в архив';

  @override
  String get logActionPlacesPlaceRestore => 'Место восстановлено';

  @override
  String get logActionReportsCaseRegister => 'Обращение зарегистрировано';

  @override
  String get logActionReportsCaseTriage => 'Определена серьёзность обращения';

  @override
  String get logActionReportsCaseAssign => 'Обращению назначен исполнитель';

  @override
  String get logActionReportsCaseReply => 'Отправлен ответ по обращению';

  @override
  String get logActionReportsCaseAppealDecision =>
      'Принято решение по апелляции';

  @override
  String get logActionReportsCaseRecordPoliceReport =>
      'Записано сообщение в полицию';

  @override
  String get logActionReportsAgeCheckResolve => 'Проверка возраста завершена';

  @override
  String get logActionReportsInvitationFileResolve =>
      'Принято решение по досье приглашений';

  @override
  String get logActionReportsStopWordCreate => 'Добавлено стоп-слово';

  @override
  String get logActionReportsStopWordUpdate => 'Изменено стоп-слово';

  @override
  String get logActionReportsStopWordArchive => 'Стоп-слово перемещено в архив';

  @override
  String get logActionReportsModerationActionApplied =>
      'Автоматическое действие модерации';

  @override
  String get logActionReportsActionApproveEvent => 'Событие одобрено';

  @override
  String get logActionReportsActionDeclineEvent => 'Событие отклонено';

  @override
  String get logActionReportsActionHideContent => 'Материал скрыт';

  @override
  String get logActionReportsActionRemoveContent => 'Материал удалён';

  @override
  String get logActionReportsActionHideProfilePhoto => 'Фото профиля скрыто';

  @override
  String get logActionReportsActionUnpublishEvent =>
      'Событие снято с публикации';

  @override
  String get logActionReportsActionCancelEvent => 'Событие отменено';

  @override
  String get logActionReportsActionWarn => 'Вынесено предупреждение';

  @override
  String get logActionReportsActionRestrict =>
      'Возможности аккаунта ограничены';

  @override
  String get logActionReportsActionSuspend => 'Аккаунт временно заблокирован';

  @override
  String get logActionReportsActionBan => 'Аккаунт заблокирован навсегда';

  @override
  String get logActionReportsActionRestore => 'Восстановлено';

  @override
  String get logActionReportsActionLiftAutomatedDecision =>
      'Отменено автоматическое решение';

  @override
  String get logActionUsersAgeReviewDecided => 'Принято решение о возрасте';

  @override
  String get logActionUsersCommercialBadgeSet => 'Изменён коммерческий значок';

  @override
  String get logActionUsersDataSubjectRequestCreated =>
      'Запрос о данных зарегистрирован';

  @override
  String get logActionUsersDataSubjectRequestVerified =>
      'Личность по запросу подтверждена';

  @override
  String get logActionUsersDataSubjectRequestExecuted =>
      'Запрос о данных исполнен';

  @override
  String get logActionUsersLegalHoldPlaced => 'Установлено удержание данных';

  @override
  String get logActionUsersLegalHoldReleased => 'Удержание данных снято';

  @override
  String get logActionUsersStaffAccountCreated =>
      'Создана учётная запись сотрудника';

  @override
  String get logActionUsersStaffAccountDisabled =>
      'Учётная запись сотрудника отключена';

  @override
  String get logActionUsersStaffAccountEnabled =>
      'Учётная запись сотрудника включена';

  @override
  String get logActionUsersStaffAccountRoleChanged =>
      'Изменена роль сотрудника';

  @override
  String get logActionUsersStaffAccountSessionsRevoked =>
      'Сеансы сотрудника завершены';

  @override
  String get logActionUsersStaffAccountSetupLinkReissued =>
      'Выдана новая ссылка настройки';

  @override
  String get logModuleAnalytics => 'Метрики';

  @override
  String get logModuleAppConfigs => 'Настройки приложения';

  @override
  String get logModuleAttendances => 'Посещения';

  @override
  String get logModuleAudits => 'Журналы';

  @override
  String get logModuleAuth => 'Вход';

  @override
  String get logModuleIncidents => 'Инциденты';

  @override
  String get logModuleLegalDocuments => 'Юридические документы';

  @override
  String get logModuleMedia => 'Файлы';

  @override
  String get logModuleNotifications => 'Уведомления';

  @override
  String get logModulePlaces => 'Места';

  @override
  String get logModuleReports => 'Модерация';

  @override
  String get logModuleUsers => 'Пользователи';

  @override
  String get logObjectAgeReview => 'Проверка возраста';

  @override
  String get logObjectAnalyticsKzUserCounts => 'Число пользователей';

  @override
  String get logObjectAnalyticsMetrics => 'Метрики';

  @override
  String get logObjectAppParameter => 'Параметр сервера';

  @override
  String get logObjectAppVersion => 'Версия приложения';

  @override
  String get logObjectAttendanceRecord => 'Запись о посещении';

  @override
  String get logObjectAuditAccessLog => 'Журнал доступа';

  @override
  String get logObjectAuditEntry => 'Запись журнала';

  @override
  String get logObjectCalendarDay => 'День календаря';

  @override
  String get logObjectEvent => 'Событие';

  @override
  String get logObjectIncident => 'Инцидент';

  @override
  String get logObjectLegalDocumentVersion => 'Версия документа';

  @override
  String get logObjectMaintenanceWindow => 'Окно техработ';

  @override
  String get logObjectMedia => 'Файл';

  @override
  String get logObjectModerationAction => 'Действие модерации';

  @override
  String get logObjectPlace => 'Место';

  @override
  String get logObjectReportCase => 'Обращение';

  @override
  String get logObjectReportCaseGroup => 'Группа обращений';

  @override
  String get logObjectStaffAccount => 'Учётная запись сотрудника';

  @override
  String get logObjectStaffAlert => 'Оповещение сотрудника';

  @override
  String get logObjectStaffPushToken => 'Уведомления в браузере';

  @override
  String get logObjectStaffSession => 'Сеанс сотрудника';

  @override
  String get logObjectStopWord => 'Стоп-слово';

  @override
  String get logObjectUser => 'Пользователь';

  @override
  String get logOpenObject => 'Открыть объект';

  @override
  String get logOpenCase => 'Открыть обращение';
}
