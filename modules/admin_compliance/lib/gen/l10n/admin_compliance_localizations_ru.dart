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
}
