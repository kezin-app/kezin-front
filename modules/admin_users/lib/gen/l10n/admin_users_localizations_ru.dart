// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminUsersLocalizationsRu extends AdminUsersLocalizations {
  AdminUsersLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get usersTitle => 'Пользователи';

  @override
  String get usersScreensLabel => 'Экраны раздела пользователей';

  @override
  String get usersRefresh => 'Обновить';

  @override
  String get usersSearchHint => 'Телефон, имя, ID пользователя или ID встречи';

  @override
  String get usersSearch => 'Найти';

  @override
  String get usersSearchHelp =>
      'Поиск по телефону записывается в журнал доступа с замаскированным номером.';

  @override
  String get usersSearchByLabel => 'Искать по';

  @override
  String get usersSearchByAuto => 'Автоматически';

  @override
  String get usersSearchByPhone => 'Телефон';

  @override
  String get usersSearchByDisplayName => 'Имя';

  @override
  String get usersSearchByUserId => 'ID пользователя';

  @override
  String get usersSearchByEventId => 'ID встречи';

  @override
  String get usersFilters => 'Фильтры';

  @override
  String usersFiltersWithCount(int count) {
    return 'Фильтры ($count)';
  }

  @override
  String get usersFiltersSubtitle => 'Сузить список пользователей';

  @override
  String get usersFiltersReset => 'Сбросить';

  @override
  String get usersFiltersApply => 'Применить';

  @override
  String get usersFilterStatus => 'Статус пользователя';

  @override
  String get usersFilterStatusAll => 'Все статусы';

  @override
  String get usersFilterStatusActive => 'Активные';

  @override
  String get usersFilterStatusBlocked => 'Заблокированные';

  @override
  String get usersColumnName => 'Имя';

  @override
  String get usersColumnPhone => 'Телефон';

  @override
  String get usersColumnStatus => 'Статус';

  @override
  String get usersColumnRegistered => 'Регистрация';

  @override
  String get usersErasedName => 'Удалённый аккаунт';

  @override
  String get usersNoPhone => 'Нет телефона';

  @override
  String usersPhoneMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get usersStatusActive => 'Активен';

  @override
  String get usersStatusSuspended => 'Приостановлен';

  @override
  String get usersStatusBanned => 'Заблокирован';

  @override
  String get usersStatusDeletionRequested => 'Запрошено удаление';

  @override
  String get usersStatusDeleted => 'Удалён';

  @override
  String get usersEmptyTitle => 'Пользователи не найдены';

  @override
  String get usersEmptyDescription => 'Аккаунтов пока нет.';

  @override
  String get usersEmptyFilteredDescription =>
      'Ничего не подходит под этот поиск или фильтр. Проверьте текст и тип поиска.';

  @override
  String get usersErrorTitle => 'Не удалось загрузить пользователей';

  @override
  String get usersErrorDescription => 'Попробуйте ещё раз чуть позже.';

  @override
  String get usersOfflineTitle => 'Нет соединения';

  @override
  String get usersOfflineDescription =>
      'Проверьте соединение и попробуйте снова.';

  @override
  String get usersSearchRefusedTitle => 'Этот поиск выполнить нельзя';

  @override
  String get usersErrorSearchInvalid =>
      'Текст не подходит к типу поиска: телефон пишется с кодом страны (+7…), ID — это UUID, длина текста — до 100 символов.';

  @override
  String get usersRetry => 'Повторить';

  @override
  String get usersOpenUnavailable => 'Профиль пока недоступен.';

  @override
  String usersPagination(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String get profileBack => 'Назад';

  @override
  String get profileRefresh => 'Обновить';

  @override
  String get profileApplyAction => 'Применить меру';

  @override
  String get profileApplyActionSemantics =>
      'Применить меру модерации к этому пользователю';

  @override
  String get profileReasonTitle => 'Зачем вы открываете этот профиль?';

  @override
  String get profileReasonDescription =>
      'Причина записывается в журнал доступа с вашим именем и временем.';

  @override
  String get profileReasonCaseReview => 'Разбор обращения';

  @override
  String get profileReasonDataSubjectRequest => 'Запрос субъекта данных';

  @override
  String get profileReasonAuthorityRequest => 'Запрос органа власти';

  @override
  String get profileReasonUserSupport => 'Поддержка пользователя';

  @override
  String get profileReasonLegalHoldReview => 'Проверка правового удержания';

  @override
  String get profileReasonOpen => 'Открыть профиль';

  @override
  String get profileLoading => 'Загрузка профиля';

  @override
  String get profileNotFoundTitle => 'Пользователь не найден';

  @override
  String get profileNotFoundDescription => 'Такого аккаунта нет.';

  @override
  String get profileCaseLinkInvalidTitle =>
      'Это обращение не связано с пользователем';

  @override
  String get profileCaseLinkInvalidDescription =>
      'Откройте профиль из обращения заявителя или пользователя, на которого жалуются.';

  @override
  String get profileErrorTitle => 'Не удалось загрузить профиль';

  @override
  String get profileErrorDescription => 'Повторите через минуту.';

  @override
  String get profileOfflineTitle => 'Нет соединения';

  @override
  String get profileOfflineDescription => 'Проверьте соединение и повторите.';

  @override
  String get profileRetry => 'Повторить';

  @override
  String get profileLevelFull => 'Ваша роль видит полный телефон и согласия.';

  @override
  String get profileLevelCaseLinked =>
      'Ваша роль видит скрытый телефон и согласия пользователя из вашего обращения.';

  @override
  String get profileLevelBasic =>
      'Ваша роль видит скрытый телефон и не видит согласия.';

  @override
  String get profileSectionDetails => 'Сведения';

  @override
  String get profileFactStatus => 'Статус';

  @override
  String get profileFactStatusUntil => 'Статус до';

  @override
  String get profileFactStatusReason => 'Причина';

  @override
  String get profileFactPhone => 'Телефон';

  @override
  String get profileFactPhoneState => 'Подтверждение телефона';

  @override
  String get profilePhoneConfirmed => 'Подтверждён';

  @override
  String get profilePhoneNotConfirmed => 'Не подтверждён';

  @override
  String get profileFactSignIn => 'Способы входа';

  @override
  String get profileSignInSms => 'SMS';

  @override
  String get profileSignInApple => 'Apple';

  @override
  String get profileSignInGoogle => 'Google';

  @override
  String get profileFactRegistered => 'Регистрация';

  @override
  String get profileFactCommercial => 'Метка «Коммерческий»';

  @override
  String get profileFactDeletionDue => 'Удаление';

  @override
  String get profileYes => 'Да';

  @override
  String get profileNo => 'Нет';

  @override
  String get profileSectionConsents => 'Согласия';

  @override
  String get profileConsentC1 => 'C1 · Персональные данные';

  @override
  String get profileConsentC2 => 'C2 · Геолокация';

  @override
  String get profileConsentC5 => 'C5 · Маркетинг';

  @override
  String get profileConsentGiven => 'Дано';

  @override
  String get profileConsentWithdrawn => 'Не дано (отозвано)';

  @override
  String profileConsentLine(String state, String time) {
    return '$state · $time';
  }

  @override
  String get profileConsentNotGiven => 'Не дано';

  @override
  String get profileConsentEarlier => 'Предыдущие записи';

  @override
  String profileConsentDocument(String name, String version) {
    return '$name · версия $version';
  }

  @override
  String get profileDocumentTermsOfService => 'Пользовательское соглашение';

  @override
  String get profileDocumentPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get profileDocumentPersonalData =>
      'Согласие на обработку персональных данных';

  @override
  String get profileDocumentLocation => 'Согласие на геолокацию';

  @override
  String get profileDocumentMarketing => 'Согласие на рассылки';

  @override
  String get profileDocumentCommunityRules => 'Правила сообщества';

  @override
  String get profileDocumentOrganizerTerms => 'Условия для организаторов';

  @override
  String get profileDocumentModerationPolicy => 'Политика модерации';

  @override
  String get profileSectionHolds => 'Правовые удержания';

  @override
  String get profileNoHolds => 'Правовых удержаний нет.';

  @override
  String profileHoldLine(String reason, String time, String by) {
    return '$reason · наложено $time, $by';
  }

  @override
  String profileHoldReleased(String time) {
    return 'Снято $time';
  }

  @override
  String get profileHoldActive => 'Действует';

  @override
  String get profileSectionStats => 'Репутация и надёжность';

  @override
  String get profileStatCreated => 'Создано встреч';

  @override
  String get profileStatHeld => 'Проведено встреч';

  @override
  String get profileStatAttended => 'Посещено встреч';

  @override
  String get profileStatCancellations => 'Отмены за 90 дней';

  @override
  String get profileStatAttendance => 'Посещаемость';

  @override
  String get profileStatReliability => 'Надёжность';

  @override
  String get profileStatNoData => 'Недостаточно данных';

  @override
  String profileStatPercent(int value) {
    return '$value %';
  }

  @override
  String profileStatReliabilityRestricted(int value) {
    return '$value %, ограничение по надёжности';
  }

  @override
  String get profileTabBlocks => 'Блокировки';

  @override
  String get profileTabReports => 'Жалобы';

  @override
  String get profileTabHistory => 'История модерации';

  @override
  String get profileTabOrganized => 'Организованные встречи';

  @override
  String get profileTabJoined => 'Посещаемые встречи';

  @override
  String get profileTabsLabel => 'Списки профиля';

  @override
  String get profileDirectionBy => 'От этого пользователя';

  @override
  String get profileDirectionAgainst => 'На этого пользователя';

  @override
  String get profileColumnItem => 'Объект';

  @override
  String get profileColumnDetails => 'Подробности';

  @override
  String get profileColumnStatus => 'Статус';

  @override
  String get profileColumnDate => 'Дата';

  @override
  String get profileTabEmptyTitle => 'Здесь пусто';

  @override
  String get profileTabEmptyDescription =>
      'В этом списке нет записей о пользователе.';

  @override
  String get profileTabErrorTitle => 'Не удалось загрузить список';

  @override
  String get profileTabErrorDescription => 'Повторите через минуту.';

  @override
  String get profileTabForbiddenTitle => 'Недоступно для вашей роли';

  @override
  String get profileTabForbiddenDescription =>
      'Обратитесь к коллеге с более широкой ролью.';

  @override
  String get profileValueReceived => 'Получено';

  @override
  String get profileValueTriaged => 'Оценено';

  @override
  String get profileValueDecided => 'Решение принято';

  @override
  String get profileValueAnswered => 'Отвечено';

  @override
  String get profileValueAppealed => 'Оспорено';

  @override
  String get profileValueClosed => 'Закрыто';

  @override
  String get profileValueActive => 'Действует';

  @override
  String get profileValueScheduled => 'Запланировано';

  @override
  String get profileValueEnded => 'Завершено';

  @override
  String get profileValueReverted => 'Отменено';

  @override
  String get profileValueDraft => 'Черновик';

  @override
  String get profileValueUnderReview => 'На рассмотрении';

  @override
  String get profileValuePublished => 'Опубликовано';

  @override
  String get profileValueHidden => 'Скрыто';

  @override
  String get profileValueCancelled => 'Отменено';

  @override
  String get profileValueCompleted => 'Завершено';

  @override
  String get profileValueGoing => 'Идёт';

  @override
  String get profileValuePending => 'Ожидает';

  @override
  String get profileValueDeclined => 'Отклонено';

  @override
  String get profileValueExpired => 'Истекло';

  @override
  String get profileValueLeft => 'Вышел';

  @override
  String get profileValueWaiting => 'Лист ожидания';

  @override
  String get profileValuePromoted => 'Переведён в участники';

  @override
  String get profileValueWarn => 'Предупреждение';

  @override
  String get profileValueRestrict => 'Ограничение';

  @override
  String get profileValueSuspend => 'Приостановка';

  @override
  String get profileValueBan => 'Блокировка';

  @override
  String get profileValueRestore => 'Восстановление';

  @override
  String get profileValueHideContent => 'Контент скрыт';

  @override
  String get profileValueRemoveContent => 'Контент удалён';

  @override
  String get profileValueHideProfilePhoto => 'Фото профиля скрыто';

  @override
  String get profileValueUnpublishEvent => 'Встреча снята с публикации';

  @override
  String get profileValueCancelEvent => 'Встреча отменена';

  @override
  String get profileValueApproveEvent => 'Встреча одобрена';

  @override
  String get profileValueDeclineEvent => 'Встреча отклонена';

  @override
  String get profileValueLiftAutomatedDecision =>
      'Автоматическое решение снято';

  @override
  String get dialogCancel => 'Отмена';

  @override
  String get reasonLabel => 'Причина';

  @override
  String reasonHelper(int max) {
    return 'От 5 до $max символов. Записывается вместе с действием.';
  }

  @override
  String reasonError(int max) {
    return 'Укажите причину от 5 до $max символов.';
  }

  @override
  String get failTitle => 'Запрос не выполнен';

  @override
  String get failForbidden => 'Недоступно для вашей роли.';

  @override
  String get failOffline => 'Нет соединения. Проверьте сеть и повторите.';

  @override
  String get failValidation => 'Проверьте введённые значения и повторите.';

  @override
  String get failUserNotFound => 'Пользователь не найден.';

  @override
  String get failGeneric => 'Что-то пошло не так. Повторите попытку.';

  @override
  String get failDsrPhoneMissing =>
      'У аккаунта нет номера телефона, код отправить нельзя. Человек использует выгрузку или удаление в приложении.';

  @override
  String get failDsrAlreadyOpen =>
      'Запрос для этого человека уже открыт. Сначала завершите его.';

  @override
  String get failOtpDeliveryFailed =>
      'Не удалось отправить код. Повторите чуть позже.';

  @override
  String get failOtpCodeInvalid =>
      'Код неверный. После пяти неверных кодов запрос отклоняется.';

  @override
  String get failDsrVerificationExpired =>
      'Код истёк или запрос отклонён. Его нельзя выполнить; зарегистрируйте новый.';

  @override
  String get failDsrInvalidState =>
      'Состояние запроса изменилось. Список обновлён.';

  @override
  String get failDsrNotFound => 'Запрос не найден.';

  @override
  String get failDsrNotVerified =>
      'Запрос ещё не подтверждён. Сначала введите код.';

  @override
  String get failDeletionAlreadyRequested =>
      'Удаление этого аккаунта уже выполняется.';

  @override
  String get profileDataRequests => 'Запросы на данные';

  @override
  String get dsrTitle => 'Запросы субъекта данных';

  @override
  String get dsrSubtitle =>
      'Запросы на выгрузку и удаление, полученные вне приложения';

  @override
  String get dsrCreate => 'Новый запрос';

  @override
  String get dsrCreateSemantics => 'Зарегистрировать запрос субъекта данных';

  @override
  String get dsrColumnType => 'Тип';

  @override
  String get dsrColumnState => 'Подтверждение';

  @override
  String get dsrColumnReceived => 'Получен';

  @override
  String get dsrColumnDue => 'Срок';

  @override
  String get dsrColumnJob => 'Задача';

  @override
  String get dsrColumnActions => 'Действия';

  @override
  String get dsrNoDueDate => 'Не запущено';

  @override
  String get dsrEmptyTitle => 'Запросов нет';

  @override
  String get dsrEmptyDescription =>
      'Для этого человека запросы не регистрировались.';

  @override
  String get dsrKeptNote =>
      'Данные, связанные с открытой жалобой или юридическим удержанием, при удалении сохраняются с ограниченным доступом; см. список удалений.';

  @override
  String get dsrKindExport => 'Выгрузка данных';

  @override
  String get dsrKindDeletion => 'Удаление аккаунта';

  @override
  String get dsrKindLabel => 'Тип запроса';

  @override
  String get dsrChannelLabel => 'Как получен';

  @override
  String get dsrChannelEmail => 'Эл. почта';

  @override
  String get dsrChannelLetter => 'Письмо';

  @override
  String get dsrChannelPhoneCall => 'Звонок';

  @override
  String get dsrChannelOther => 'Другое';

  @override
  String get dsrNoteLabel => 'Заметка (необязательно)';

  @override
  String get dsrStatusAwaiting => 'Ждёт код';

  @override
  String get dsrStatusVerified => 'Подтверждён';

  @override
  String get dsrStatusExecuted => 'Выполнен';

  @override
  String get dsrStatusRejected => 'Отклонён';

  @override
  String get dsrJobAwaiting =>
      'Код отправлен на номер аккаунта; он действует 30 минут.';

  @override
  String get dsrJobVerified => 'Готов к выполнению';

  @override
  String get dsrJobRejected => 'Отклонён: выполнить его нельзя.';

  @override
  String dsrJobExportStarted(String date) {
    return 'Выгрузка запущена (срок $date). Файл JSON доставляется в приложении.';
  }

  @override
  String dsrJobDeletionStarted(String date) {
    return 'Вход заблокирован (удаление до $date). Данные по жалобе или удержанию сохраняются.';
  }

  @override
  String get dsrCreateTitle => 'Зарегистрировать запрос субъекта данных';

  @override
  String get dsrCreateDescription =>
      'Код отправляется на номер аккаунта. Человек сообщит его вам.';

  @override
  String get dsrCreateSubmit => 'Зарегистрировать и отправить код';

  @override
  String get dsrCodeSent => 'Код отправлен на номер аккаунта';

  @override
  String get dsrEnterCode => 'Ввести код';

  @override
  String get dsrVerifyTitle => 'Введите код';

  @override
  String get dsrVerifyDescription =>
      'Попросите у человека шестизначный код. После пяти неверных кодов или 30 минут запрос отклоняется навсегда.';

  @override
  String get dsrVerifySubmit => 'Подтвердить';

  @override
  String get dsrCodeLabel => 'Код';

  @override
  String get dsrCodeHelper => 'Шесть цифр';

  @override
  String get dsrCodeSemantics =>
      'Шестизначный код подтверждения, который назвал человек';

  @override
  String get dsrVerified => 'Запрос подтверждён';

  @override
  String get dsrExecuteExport => 'Выгрузить данные';

  @override
  String get dsrExecuteDeletion => 'Выполнить удаление';

  @override
  String get dsrExecuteExportTitle => 'Выгрузить данные?';

  @override
  String get dsrExecuteExportDescription =>
      'Файл JSON готовится и доставляется человеку в приложении в течение 10 рабочих дней.';

  @override
  String get dsrExecuteDeletionTitle => 'Выполнить удаление?';

  @override
  String get dsrExecuteDeletionDescription =>
      'Вход блокируется сразу, удаление завершается в течение 15 рабочих дней. Данные по открытой жалобе или юридическому удержанию сохраняются с ограниченным доступом. Это нельзя отменить.';

  @override
  String get dsrExportStarted => 'Выгрузка запущена';

  @override
  String get dsrDeletionStarted => 'Удаление запущено: вход заблокирован';

  @override
  String get failLegalHoldNotFound => 'Юридическое удержание не найдено.';

  @override
  String get failLegalHoldAlreadyReleased =>
      'Это юридическое удержание уже снято.';

  @override
  String get profileHoldPlace => 'Установить юридическое удержание';

  @override
  String get profileHoldRelease => 'Снять';

  @override
  String profileHoldReleaseSemantics(String reason) {
    return 'Снять юридическое удержание: $reason';
  }

  @override
  String get profileHoldPlaceTitle => 'Установить юридическое удержание';

  @override
  String get profileHoldPlaceDescription =>
      'Данные не удаляются, пока открыта жалоба или запрос органа. Выполняемое удаление отображается как частично удержанное.';

  @override
  String get profileHoldPlaceSubmit => 'Установить';

  @override
  String get profileHoldPlaced => 'Юридическое удержание установлено';

  @override
  String get profileHoldReleaseTitle => 'Снять юридическое удержание';

  @override
  String profileHoldReleaseDescription(String reason) {
    return 'Удержание «$reason» завершается. Частично удержанное удаление продолжит стирание этой области при следующем запуске.';
  }

  @override
  String get profileHoldReleaseSubmit => 'Снять удержание';

  @override
  String get profileHoldReleasedSnack => 'Юридическое удержание снято';

  @override
  String get usersLinkDeletions => 'Удаления';

  @override
  String get deletionTitle => 'Удаления аккаунтов';

  @override
  String get deletionSubtitle =>
      'Каждое удаление относительно срока в 15 рабочих дней';

  @override
  String get deletionEmptyTitle => 'Удалений нет';

  @override
  String get deletionEmptyDescription => 'Задач на удаление нет.';

  @override
  String get deletionColumnUser => 'Аккаунт';

  @override
  String get deletionColumnStarted => 'Кем запущено';

  @override
  String get deletionColumnStatus => 'Статус';

  @override
  String get deletionColumnDue => 'Срок';

  @override
  String get deletionColumnHeld => 'Удержанные области';

  @override
  String deletionUserRef(String id) {
    return '…$id';
  }

  @override
  String get deletionDueSoon => 'Скоро срок';

  @override
  String get deletionNothingHeld => 'Ничего не удержано';

  @override
  String get deletionStatusRequested => 'Запрошено';

  @override
  String get deletionStatusSignInBlocked => 'Вход заблокирован';

  @override
  String get deletionStatusCompleted => 'Завершено';

  @override
  String get deletionStatusPartiallyHeld => 'Частично удержано';

  @override
  String get deletionSourceUser => 'Пользователь';

  @override
  String get deletionSourceStaff => 'Сотрудник';

  @override
  String get deletionReasonUserRequest => 'Запрос пользователя';

  @override
  String get deletionReasonConsentWithdrawn => 'Согласие отозвано';

  @override
  String get deletionReasonDataSubjectRequest => 'Запрос субъекта данных';

  @override
  String get deletionReasonUnderAge => 'Несовершеннолетний';

  @override
  String get profileSectionCommercial => 'Значок «Коммерческий»';

  @override
  String get profileCommercialNotSet => 'Значок не установлен.';

  @override
  String get profileCommercialSetByUser => 'Значок установил сам пользователь.';

  @override
  String get profileCommercialSetByModerator => 'Значок установил модератор.';

  @override
  String get profileCommercialHelp =>
      'Пользователь не может снять значок, установленный модератором. Чтобы предупредить пользователя, примените действие через обращение.';

  @override
  String get profileCommercialSet => 'Установить значок';

  @override
  String get profileCommercialClear => 'Снять значок';

  @override
  String get profileCommercialSetTitle => 'Установить значок «Коммерческий»';

  @override
  String get profileCommercialSetDescription =>
      'Для пользователя, который берёт плату вне приложения. Изменение записывается с вашей причиной.';

  @override
  String get profileCommercialClearTitle => 'Снять значок «Коммерческий»';

  @override
  String get profileCommercialClearDescription =>
      'Значок снимается с профиля. Изменение записывается с вашей причиной.';

  @override
  String get profileCommercialWasSet => 'Значок установлен';

  @override
  String get profileCommercialWasCleared => 'Значок снят';

  @override
  String get failStaffEmailTaken => 'Аккаунт с такой почтой уже существует.';

  @override
  String get failStaffEmergencyRole =>
      'Аварийный аккаунт должен иметь роль суперадминистратора.';

  @override
  String get failStaffSelfChange =>
      'Нельзя менять свою роль или отключать свой аккаунт.';

  @override
  String get failStaffLastSuperAdmin =>
      'Последнего активного суперадминистратора нельзя понизить или отключить.';

  @override
  String get failStaffNotFound => 'Аккаунт сотрудника не найден.';

  @override
  String get usersLinkStaff => 'Аккаунты сотрудников';

  @override
  String get staffTitle => 'Аккаунты сотрудников';

  @override
  String get staffSubtitle => 'У кого есть доступ к админке и с какой ролью';

  @override
  String get staffEmptyTitle => 'Аккаунтов сотрудников нет';

  @override
  String get staffEmptyDescription => 'Создайте первый аккаунт сотрудника.';

  @override
  String get staffCreate => 'Создать аккаунт';

  @override
  String get staffColumnName => 'Имя';

  @override
  String get staffColumnEmail => 'Эл. почта';

  @override
  String get staffColumnRole => 'Роль';

  @override
  String get staffColumnState => 'Состояние';

  @override
  String get staffColumnLastSignIn => 'Последний вход';

  @override
  String get staffColumnActions => 'Действия';

  @override
  String get staffNeverSignedIn => 'Не входил';

  @override
  String get staffEmergencyMarker => 'Аварийный';

  @override
  String get staffRoleSuperAdmin => 'Суперадминистратор';

  @override
  String get staffRoleAdmin => 'Администратор';

  @override
  String get staffRoleModerator => 'Модератор';

  @override
  String get staffRoleSupport => 'Поддержка';

  @override
  String get staffStateInvited => 'Приглашён';

  @override
  String get staffStateActive => 'Активен';

  @override
  String get staffStateLocked => 'Заблокирован';

  @override
  String get staffStateDisabled => 'Отключён';

  @override
  String staffActionSemantics(String action, String name) {
    return '$action: $name';
  }

  @override
  String get staffDisableAction => 'Отключить';

  @override
  String get staffEnableAction => 'Включить';

  @override
  String get staffCreateTitle => 'Создать аккаунт сотрудника';

  @override
  String get staffCreateDescription =>
      'Новый сотрудник получит одноразовую ссылку для установки пароля. Она показывается один раз после создания аккаунта.';

  @override
  String get staffCreateSubmit => 'Создать аккаунт';

  @override
  String get staffEmailLabel => 'Эл. почта';

  @override
  String get staffEmailInvalid => 'Введите email, например name@example.com';

  @override
  String get staffNameInvalid => 'Введите от 2 до 40 символов';

  @override
  String get staffNameLabel => 'Отображаемое имя';

  @override
  String get staffNameHelper => 'От 2 до 40 символов';

  @override
  String get staffRoleLabel => 'Роль';

  @override
  String get staffEmergencyLabel => 'Аварийный аккаунт администратора';

  @override
  String get staffEmergencyDescription => 'Только с ролью суперадминистратора.';

  @override
  String get staffNewRoleLabel => 'Новая роль';

  @override
  String get staffRoleChangeTitle => 'Сменить роль';

  @override
  String staffRoleChangeDescription(String name) {
    return 'Выберите новую роль для $name. Изменение записывается с вашей причиной.';
  }

  @override
  String get staffRoleChangeSubmit => 'Сменить роль';

  @override
  String get staffRoleChanged => 'Роль изменена';

  @override
  String get staffDisableTitle => 'Отключить аккаунт';

  @override
  String staffDisableDescription(String name) {
    return '$name больше не сможет войти, все сессии завершаются.';
  }

  @override
  String get staffDisableSubmit => 'Отключить';

  @override
  String get staffDisabled => 'Аккаунт отключён';

  @override
  String get staffEnableTitle => 'Включить аккаунт';

  @override
  String staffEnableDescription(String name) {
    return '$name снова сможет войти с текущим паролем.';
  }

  @override
  String get staffEnableSubmit => 'Включить';

  @override
  String get staffEnabled => 'Аккаунт включён';

  @override
  String get staffRevokeTitle => 'Выйти везде';

  @override
  String staffRevokeDescription(String name) {
    return 'Все сессии $name завершаются сразу.';
  }

  @override
  String get staffRevokeSubmit => 'Завершить сессии';

  @override
  String get staffRevoked => 'Сотрудник вышел на всех устройствах';

  @override
  String get staffReissueTitle => 'Выдать новую ссылку';

  @override
  String staffReissueDescription(String name) {
    return 'Для забытого пароля. Пароль $name перестаёт работать сразу, прежние ссылки аннулируются, все сессии завершаются. Новая ссылка показывается один раз.';
  }

  @override
  String get staffReissueSubmit => 'Выдать ссылку';

  @override
  String get staffReissued => 'Новая ссылка выдана';

  @override
  String get staffLinkTitle => 'Ссылка для установки пароля';

  @override
  String staffLinkDescription(String name, String expires) {
    return 'Передайте эту ссылку $name лично. Она работает один раз и истекает $expires.';
  }

  @override
  String get staffLinkSemantics => 'Одноразовая ссылка для установки пароля';

  @override
  String get staffLinkCopy => 'Скопировать ссылку';

  @override
  String get staffLinkCopied => 'Ссылка скопирована';

  @override
  String get staffLinkDone => 'Готово';

  @override
  String get staffLinkOnceTitle => 'Показывается один раз';

  @override
  String get staffLinkOnceMessage =>
      'После закрытия окна ссылку показать снова нельзя. Можно выдать новую.';

  @override
  String userDocumentTitle(String id) {
    return 'Пользователь $id';
  }
}
