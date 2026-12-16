// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_moderation_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminModerationLocalizationsRu extends AdminModerationLocalizations {
  AdminModerationLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get queueTitle => 'Очередь модерации';

  @override
  String get moderationScreensLabel => 'Экраны модерации';

  @override
  String get moderationLinkQueue => 'Очередь';

  @override
  String get queueTableLabel => 'Очередь модерации';

  @override
  String get queueRefresh => 'Обновить';

  @override
  String get queueFilters => 'Фильтры';

  @override
  String queueFiltersWithCount(int count) {
    return 'Фильтры ($count)';
  }

  @override
  String get queueFiltersSubtitle => 'Сузить очередь';

  @override
  String get queueFiltersReset => 'Сбросить';

  @override
  String get queueFiltersApply => 'Применить';

  @override
  String get queueFilterAll => 'Все';

  @override
  String get queueFilterItemKind => 'Элемент';

  @override
  String get queueFilterCaseKind => 'Тип обращения';

  @override
  String get queueFilterSeverity => 'Серьёзность';

  @override
  String get queueFilterStatus => 'Статус';

  @override
  String get queueFilterAssignee => 'Исполнитель';

  @override
  String get queueFilterAssigneeAnyone => 'Любой';

  @override
  String get queueFilterAssigneeMe => 'Назначено мне';

  @override
  String get queueFilterAssigneeUnassigned => 'Не назначено';

  @override
  String get queueFilterOverdueOnly => 'Только просроченные';

  @override
  String get queueColumnCase => 'Обращение';

  @override
  String get queueColumnKindCategory => 'Тип и категория';

  @override
  String get queueColumnTarget => 'Объект';

  @override
  String queueReportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жалобы',
      many: '$count жалоб',
      few: '$count жалобы',
      one: '$count жалоба',
    );
    return '$_temp0';
  }

  @override
  String get queueColumnSeverity => 'Серьёзность';

  @override
  String get queueColumnStatus => 'Статус';

  @override
  String get queueColumnStatusAssignee => 'Статус и исполнитель';

  @override
  String get queueColumnLegalDeadline => 'Юридический срок';

  @override
  String get queueColumnTargetDeadline => 'Целевой срок';

  @override
  String get queueEmptyValue => '-';

  @override
  String get queueNoCaseNumber => 'Без номера';

  @override
  String get queueUnassigned => 'Не назначено';

  @override
  String get queueNoCategory => 'Без категории';

  @override
  String get queueNoSeverity => 'Не задана';

  @override
  String get queueItemCase => 'Обращение';

  @override
  String get queueItemCaseGroup => 'Группа обращений';

  @override
  String get queueItemInvitationFile => 'Файл приглашений';

  @override
  String get queueKindReport => 'Жалоба';

  @override
  String get queueKindAppeal => 'Апелляция';

  @override
  String get queueKindGuestComplaint => 'Жалоба гостя';

  @override
  String get queueKindEventReview => 'Проверка встречи';

  @override
  String get queueKindStaffReport => 'Обращение сотрудника';

  @override
  String get queueTargetEvent => 'Встреча';

  @override
  String get queueTargetUser => 'Пользователь';

  @override
  String get queueTargetAvatar => 'Аватар';

  @override
  String get queueTargetCoverPhoto => 'Обложка';

  @override
  String get queueTargetMessage => 'Сообщение';

  @override
  String get queueTargetInvitation => 'Приглашение';

  @override
  String get queueTargetPlatform => 'Платформа';

  @override
  String get queueTargetPhoto => 'Фото';

  @override
  String get queueStatusReceived => 'Получено';

  @override
  String get queueStatusTriaged => 'Рассмотрено';

  @override
  String get queueStatusDecided => 'Решено';

  @override
  String get queueStatusAnswered => 'Отвечено';

  @override
  String get queueStatusAppealed => 'Обжаловано';

  @override
  String get queueStatusClosed => 'Закрыто';

  @override
  String get queueDeadlineOverdue => 'Просрочено';

  @override
  String get queueDeadlineAlerted => 'Использовано 80 % времени';

  @override
  String queueDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count дня',
      many: 'через $count дней',
      few: 'через $count дня',
      one: 'через $count день',
    );
    return '$_temp0';
  }

  @override
  String queueDueInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count часа',
      many: 'через $count часов',
      few: 'через $count часа',
      one: 'через $count час',
    );
    return '$_temp0';
  }

  @override
  String queueDueInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count минуты',
      many: 'через $count минут',
      few: 'через $count минуты',
      one: 'через $count минуту',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просрочено на $count дня',
      many: 'просрочено на $count дней',
      few: 'просрочено на $count дня',
      one: 'просрочено на $count день',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просрочено на $count часа',
      many: 'просрочено на $count часов',
      few: 'просрочено на $count часа',
      one: 'просрочено на $count час',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'просрочено на $count минуты',
      many: 'просрочено на $count минут',
      few: 'просрочено на $count минуты',
      one: 'просрочено на $count минуту',
    );
    return '$_temp0';
  }

  @override
  String get queueEmptyTitle => 'Очередь пуста';

  @override
  String get queueEmptyDescription =>
      'Открытых обращений нет. Новые жалобы появятся здесь.';

  @override
  String get queueEmptyFilteredDescription =>
      'Под эти фильтры ничего не подходит.';

  @override
  String get queueErrorTitle => 'Не удалось загрузить очередь';

  @override
  String get queueErrorDescription => 'Что-то пошло не так. Повторите попытку.';

  @override
  String get queueOfflineTitle => 'Нет соединения';

  @override
  String get queueOfflineDescription =>
      'Проверьте подключение к интернету и повторите попытку.';

  @override
  String get queueRetry => 'Повторить';

  @override
  String queuePagination(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get queueOpenUnavailable => 'Открыть обращение пока нельзя.';

  @override
  String get queueCategoryR1 => 'R1 · Угроза или опасное поведение';

  @override
  String get queueCategoryR2 => 'R2 · Подозрение на несовершеннолетнего';

  @override
  String get queueCategoryR3 => 'R3 · Сексуальный контент или домогательство';

  @override
  String get queueCategoryR4 => 'R4 · Мошенничество, скрытые деньги, фишинг';

  @override
  String get queueCategoryR5 => 'R5 · Незаконный контент';

  @override
  String get queueCategoryR6 => 'R6 · Преследование или травля';

  @override
  String get queueCategoryR7 => 'R7 · Дискриминация';

  @override
  String get queueCategoryR8 => 'R8 · Запрещённая реклама';

  @override
  String get queueCategoryR9 =>
      'R9 · Организатор не пришёл или встреча не соответствует карточке';

  @override
  String get queueCategoryR10 => 'R10 · Систематические неявки участника';

  @override
  String get queueCategoryR11 => 'R11 · Спам';

  @override
  String get queueCategoryR12 => 'R12 · Выдача себя за другого';

  @override
  String get queueCategoryR13 => 'R13 · Моё изображение без согласия';

  @override
  String get queueCategoryR14 => 'R14 · Политическое собрание';

  @override
  String get queueCategoryR15 => 'R15 · Действие платформы';

  @override
  String get queueCategoryR16 => 'R16 · Другое';

  @override
  String get queueCategoryR17 =>
      'R17 · Встреча с сексуальной целью или для знакомств';

  @override
  String get caseBack => 'Назад к очереди';

  @override
  String caseTitle(String number) {
    return 'Обращение $number';
  }

  @override
  String get caseRefresh => 'Обновить';

  @override
  String get caseRetry => 'Повторить';

  @override
  String get caseLoading => 'Загрузка обращения';

  @override
  String get caseErrorTitle => 'Не удалось загрузить обращение';

  @override
  String get caseErrorDescription => 'Повторите через минуту.';

  @override
  String get caseOfflineTitle => 'Нет соединения';

  @override
  String get caseOfflineDescription => 'Проверьте соединение и повторите.';

  @override
  String get caseNotFoundTitle => 'Обращение не найдено';

  @override
  String get caseNotFoundDescription =>
      'Возможно, его удалили или ссылка неверна.';

  @override
  String get caseAssignToMe => 'Назначить на меня';

  @override
  String get caseChangeAssignee => 'Сменить исполнителя';

  @override
  String caseAssignTo(String name) {
    return 'Назначить: $name';
  }

  @override
  String get caseUnassign => 'Снять исполнителя';

  @override
  String caseAssignedTo(String name) {
    return 'Исполнитель: $name.';
  }

  @override
  String get caseUnassigned => 'Исполнитель снят.';

  @override
  String get caseAssignErrorClosed =>
      'Обращение закрыто, исполнителя нельзя менять.';

  @override
  String get caseAssignErrorInvalid =>
      'Этому сотруднику нельзя назначать обращения.';

  @override
  String get caseAssignErrorForbidden =>
      'Ваша роль не позволяет назначать исполнителей.';

  @override
  String get caseAssignError => 'Назначение не сохранилось. Повторите.';

  @override
  String get caseSectionOverview => 'Обращение';

  @override
  String get caseFactKind => 'Тип';

  @override
  String get caseFactSource => 'Источник';

  @override
  String get caseFactStatus => 'Статус';

  @override
  String get caseFactSeverity => 'Серьёзность';

  @override
  String get caseFactSuggestedSeverity => 'Рекомендуемая серьёзность';

  @override
  String get caseFactCategory => 'Категория';

  @override
  String get caseFactAssignee => 'Исполнитель';

  @override
  String get caseFactReceived => 'Получено';

  @override
  String get caseFactLegalDeadline => 'Юридический срок';

  @override
  String get caseFactTargetDeadline => 'Целевой срок';

  @override
  String get caseFactTriageDeadline => 'Срок оценки';

  @override
  String get caseFactReviewDue => 'Срок проверки';

  @override
  String get caseFactOutcome => 'Итог';

  @override
  String get caseFactBadFaith => 'Недобросовестная жалоба';

  @override
  String get caseFactGroup => 'Группа обращений';

  @override
  String get caseYes => 'Да';

  @override
  String get caseNo => 'Нет';

  @override
  String get caseNone => '-';

  @override
  String get caseSourceApp => 'Приложение';

  @override
  String get caseSourceWebForm => 'Веб-форма (гость)';

  @override
  String get caseSourceStaff => 'Зарегистрировано сотрудником';

  @override
  String get caseSourceSystem => 'Система';

  @override
  String get caseOutcomeActionTaken => 'Принято решение';

  @override
  String get caseOutcomeNoViolation => 'Нарушение не найдено';

  @override
  String caseDeadlineOverdue(String relative) {
    return 'Просрочено: $relative';
  }

  @override
  String caseDeadlineAlerted(String relative) {
    return 'Использовано 80 % времени: $relative';
  }

  @override
  String caseDeadlineValue(String relative, String absolute) {
    return '$relative, $absolute';
  }

  @override
  String caseGroupValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обращения по одному объекту',
      many: '$count обращений по одному объекту',
      few: '$count обращения по одному объекту',
      one: '$count обращение по одному объекту',
    );
    return '$_temp0';
  }

  @override
  String caseInvitationFileValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жалобы на отправителя',
      many: '$count жалоб на отправителя',
      few: '$count жалобы на отправителя',
      one: '$count жалоба на отправителя',
    );
    return '$_temp0';
  }

  @override
  String get caseOpenGroup => 'Открыть группу обращений';

  @override
  String get caseOpenInvitationFile => 'Открыть досье приглашений';

  @override
  String get caseSectionReport => 'Жалоба';

  @override
  String get caseNoDescription => 'Без текста: жалоба в одно нажатие.';

  @override
  String get caseFactReporter => 'Автор жалобы';

  @override
  String get caseReporterGuest => 'Гость (без аккаунта)';

  @override
  String get caseFactReporterEmail => 'E-mail автора';

  @override
  String get caseFactHappenedOffline => 'Произошло офлайн';

  @override
  String get caseFactOfflineDate => 'Дата офлайн-встречи';

  @override
  String get caseFactContactAllowed => 'Можно связаться';

  @override
  String get caseFactDepicted => 'Автор — изображённый человек';

  @override
  String get caseSectionEvidence => 'Доказательства';

  @override
  String get caseNoEvidence => 'Изображений нет.';

  @override
  String get caseEvidenceViewer => 'Доказательства к жалобе';

  @override
  String get caseSectionTarget => 'Объект на момент жалобы';

  @override
  String get caseFactTargetType => 'Тип';

  @override
  String get caseFactTargetTitle => 'Название';

  @override
  String get caseFactTargetOwner => 'Владелец';

  @override
  String get caseFactCaptured => 'Снимок сделан';

  @override
  String get caseTargetRemoved =>
      'Контент удалён. Это снимок на момент жалобы.';

  @override
  String get caseNoSnapshot => 'Снимок объекта не сохранён.';

  @override
  String get caseSnapshotNoDetails => 'В снимке нет других данных.';

  @override
  String get caseFactDescription => 'Описание';

  @override
  String get caseFactStartsAt => 'Начало';

  @override
  String get caseFactPlace => 'Место';

  @override
  String get caseFactAbout => 'О себе';

  @override
  String get caseFactInvitationText => 'Текст приглашения';

  @override
  String get caseFactSender => 'Отправитель';

  @override
  String get caseFactEvent => 'Встреча';

  @override
  String get caseFactMessage => 'Сообщение, на которое пожаловались';

  @override
  String get caseSnapshotHistory => 'История изменений';

  @override
  String get caseSnapshotMessages => 'Сообщения рядом';

  @override
  String get caseSnapshotMessageReported => 'жалоба';

  @override
  String caseSnapshotMessageLine(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String get caseSnapshotPhotos => 'Фото в снимке';

  @override
  String get caseSnapshotViewer => 'Фото из снимка';

  @override
  String get caseOpenProfile => 'Открыть профиль владельца';

  @override
  String get caseOpenEvent => 'Открыть карточку встречи';

  @override
  String get caseSectionReporterCases => 'Другие обращения автора жалобы';

  @override
  String get caseSectionOwnerCases => 'Другие обращения на владельца объекта';

  @override
  String get caseHistoryFiled => 'Подано жалоб';

  @override
  String get caseHistoryBadFaith => 'Недобросовестных';

  @override
  String get caseHistoryAgainst => 'Жалоб на него';

  @override
  String get caseHistoryActions => 'Мер за 12 месяцев';

  @override
  String get caseListColumnReporter => 'Автор жалобы';

  @override
  String get caseListEmptyTitle => 'Других обращений нет';

  @override
  String get caseListEmptyDescription => 'Раньше обращений не было.';

  @override
  String get caseListErrorTitle => 'Не удалось загрузить список';

  @override
  String get caseListErrorDescription => 'Повторите через минуту.';

  @override
  String get caseListTableLabelReporter => 'Другие обращения автора жалобы';

  @override
  String get caseListTableLabelOwner => 'Другие обращения на владельца объекта';

  @override
  String get caseSectionActions => 'Принятые меры';

  @override
  String get caseNoActions => 'По обращению мер пока нет.';

  @override
  String get caseActionsLabel => 'Меры по обращению';

  @override
  String caseActionLine(String type, String status) {
    return '$type ($status)';
  }

  @override
  String caseActionLineInterim(String type, String status) {
    return '$type, временная ($status)';
  }

  @override
  String caseActionDetail(String rule, String reason) {
    return '$rule: $reason';
  }

  @override
  String get caseActionApproveEvent => 'Встреча одобрена';

  @override
  String get caseActionDeclineEvent => 'Встреча отклонена';

  @override
  String get caseActionHideContent => 'Контент скрыт';

  @override
  String get caseActionRemoveContent => 'Контент удалён';

  @override
  String get caseActionHideProfilePhoto => 'Фото профиля скрыто';

  @override
  String get caseActionUnpublishEvent => 'Встреча снята с публикации';

  @override
  String get caseActionCancelEvent => 'Встреча отменена';

  @override
  String get caseActionWarn => 'Предупреждение';

  @override
  String get caseActionRestrict => 'Ограничение';

  @override
  String get caseActionSuspend => 'Приостановка';

  @override
  String get caseActionBan => 'Блокировка';

  @override
  String get caseActionRestore => 'Восстановлено';

  @override
  String get caseActionLiftAutomatedDecision =>
      'Автоматическое решение отменено';

  @override
  String get caseActionStatusScheduled => 'запланирована';

  @override
  String get caseActionStatusActive => 'действует';

  @override
  String get caseActionStatusEnded => 'завершена';

  @override
  String get caseActionStatusReverted => 'отменена';

  @override
  String get caseSectionReply => 'Ответ автору жалобы';

  @override
  String get caseNoReply => 'Ответ ещё не отправлен.';

  @override
  String caseReplySent(String time, String name) {
    return 'Отправлено $time, автор ответа: $name';
  }

  @override
  String caseReplyAppealUntil(String time) {
    return 'Можно обжаловать до $time';
  }

  @override
  String get caseSectionTimeline => 'История обращения';

  @override
  String get caseTimelineLabel => 'История обращения';

  @override
  String get caseNoTimeline => 'Шагов пока нет.';

  @override
  String get caseTimelineSystem => 'Система';

  @override
  String get caseGroupTitle => 'Группа обращений';

  @override
  String get caseGroupTableLabel => 'Обращения группы';

  @override
  String get caseGroupNote =>
      'Каждый автор жалобы в этой группе получит ответ.';

  @override
  String get caseGroupEmptyTitle => 'В группе нет обращений';

  @override
  String get caseGroupEmptyDescription => 'У группы нет обращений.';

  @override
  String caseGroupPagination(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get caseSectionTriage => 'Первичная оценка';

  @override
  String get caseTriageIntro =>
      'Задайте серьёзность обращения. Сервер пересчитает целевой срок; юридический срок не меняется.';

  @override
  String caseTriageSuggested(String severity) {
    return 'Рекомендуемая серьёзность: $severity';
  }

  @override
  String caseTriageRepetition(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'За последние 12 месяцев: $count меры того же уровня.',
      many: 'За последние 12 месяцев: $count мер того же уровня.',
      few: 'За последние 12 месяцев: $count меры того же уровня.',
      one: 'За последние 12 месяцев: $count мера того же уровня.',
      zero: 'За последние 12 месяцев нет мер того же уровня.',
    );
    return '$_temp0';
  }

  @override
  String get caseTriageRule =>
      'Две меры одного уровня за 12 месяцев повышают следующее обращение на один уровень.';

  @override
  String severitySpoken(int level) {
    return 'Уровень серьёзности $level';
  }

  @override
  String get caseTriageGroupLabel => 'Серьёзность';

  @override
  String get caseTriageS1 => 'Временная мера немедленно';

  @override
  String get caseTriageS2 => 'Удаление контента или блокировка на 7–30 дней';

  @override
  String get caseTriageS3 => 'Предупреждение или исправление';

  @override
  String get caseTriageS4 => 'Автоматическое ограничение';

  @override
  String get caseTriageNoteLabel => 'Заметка (необязательно)';

  @override
  String get caseTriageNoteHelper => 'Видна только сотрудникам.';

  @override
  String get caseSeverityNotSet => 'Не задана при оценке';

  @override
  String get caseActionNoticeTriageTitle => 'Сначала задайте серьёзность';

  @override
  String get caseActionNoticeTriage =>
      'Для постоянной блокировки серьёзность должна быть задана при первичной оценке. Значение по категории — только рекомендация. Закройте окно, задайте серьёзность в разделе первичной оценки обращения и затем примените блокировку.';

  @override
  String get caseActionErrorTriageRequired =>
      'Блокировка не применена: серьёзность обращения не задана при первичной оценке. Закройте окно и задайте её в разделе первичной оценки.';

  @override
  String get caseTriageSubmit => 'Задать серьёзность';

  @override
  String caseTriageSaved(String severity) {
    return 'Серьёзность: $severity.';
  }

  @override
  String get caseTriageErrorClosed =>
      'Обращение закрыто, оценку задать нельзя.';

  @override
  String get caseTriageErrorForbidden =>
      'Ваша роль не позволяет оценивать обращения.';

  @override
  String get caseTriageErrorNotFound => 'Обращение не найдено.';

  @override
  String get caseTriageError => 'Серьёзность не сохранена. Попробуйте ещё раз.';

  @override
  String get caseInterimBannerTitle => 'Нужна временная мера';

  @override
  String get caseInterimBannerMessage =>
      'Для обращения S1 нужна временная мера: скрыть контент или приостановить аккаунт до проверки. Обращение остаётся отмеченным, пока мера не применена.';

  @override
  String get caseInterimDialogTitle => 'Нужна временная мера';

  @override
  String get caseInterimDialogDescription =>
      'Для обращения S1 нужна временная мера немедленно: скрыть контент или приостановить аккаунт до проверки. Если применить её позже, обращение остаётся отмеченным, пока мера не применена.';

  @override
  String get caseInterimDialogLater => 'Применить позже';

  @override
  String get caseActionApplyButton => 'Применить действие';

  @override
  String get caseActionDialogTitle => 'Применить действие';

  @override
  String get caseActionDialogDescription =>
      'Пользователь получит уведомление с правилом, фактами и способом обжалования. Действие записывается в журнал и не редактируется.';

  @override
  String get caseActionInterimDialogTitle => 'Применить временную меру';

  @override
  String get caseActionInterimDialogDescription =>
      'Скройте контент или приостановите аккаунт до рассмотрения. Действие записывается как временная мера.';

  @override
  String get caseActionRestoreDialogTitle => 'Восстановить';

  @override
  String caseActionRestoreDialogDescription(String action) {
    return 'Отменяет прежнее действие: $action.';
  }

  @override
  String get caseActionSubmit => 'Применить';

  @override
  String get caseActionRestoreSubmit => 'Восстановить';

  @override
  String get caseActionCancel => 'Отмена';

  @override
  String get caseActionTypeLabel => 'Действие';

  @override
  String get caseActionTypePlaceholder => 'Выберите действие';

  @override
  String get caseActionChoiceApproveEvent => 'Одобрить встречу';

  @override
  String get caseActionChoiceDeclineEvent => 'Отклонить встречу';

  @override
  String get caseActionChoiceHideContent => 'Скрыть контент';

  @override
  String get caseActionChoiceRemoveContent => 'Удалить контент';

  @override
  String get caseActionChoiceHideProfilePhoto => 'Скрыть фото профиля';

  @override
  String get caseActionChoiceUnpublishEvent => 'Снять встречу с публикации';

  @override
  String get caseActionChoiceCancelEvent => 'Отменить встречу';

  @override
  String get caseActionChoiceWarn => 'Предупредить пользователя';

  @override
  String get caseActionChoiceRestrict => 'Ограничить пользователя';

  @override
  String get caseActionChoiceSuspend => 'Приостановить аккаунт';

  @override
  String get caseActionChoiceBan => 'Заблокировать навсегда';

  @override
  String get caseActionChoiceRestore => 'Восстановить';

  @override
  String get caseActionChoiceLiftAutomatedDecision =>
      'Снять автоматическое решение';

  @override
  String get caseActionRuleLabel => 'Правило';

  @override
  String get caseActionRulePlaceholder => 'Выберите правило';

  @override
  String get caseActionRuleLabelOptional => 'Правило (необязательно)';

  @override
  String get caseActionRuleHelper => 'Указывается пользователю.';

  @override
  String get caseActionReasonLabel => 'Основание';

  @override
  String get caseActionReasonLabelOptional => 'Основание (необязательно)';

  @override
  String get caseActionReasonHelper =>
      'Факты, на которые вы опираетесь. Их увидит пользователь.';

  @override
  String get caseActionRestrictionLabel => 'Ограничение';

  @override
  String get caseActionRestrictionNoPublicEvents =>
      'Без создания публичных встреч';

  @override
  String get caseActionRestrictionApprovalOnly => 'Участие только по заявке';

  @override
  String get caseActionRestrictionInvitationCooldown => 'Пауза в приглашениях';

  @override
  String get caseActionDurationLabel => 'Срок, дней';

  @override
  String caseActionDurationHelper(int min, int max) {
    return 'От $min до $max дней.';
  }

  @override
  String get caseActionEvidenceLabel =>
      'Ссылка на доказательство (необязательно)';

  @override
  String get caseActionEvidenceHelper => 'Скриншот, документ или ссылка.';

  @override
  String get caseActionAuthorityLabel =>
      'Номер предписания органа (необязательно)';

  @override
  String get caseActionAuthorityHelper =>
      'Заполните, если контент удаляется по предписанию органа. Срок предписания укажите в основании.';

  @override
  String get caseActionFollowUpLabel =>
      'Также приостановить аккаунт владельца (P19)';

  @override
  String get caseActionFollowUpDurationLabel => 'Приостановка, дней';

  @override
  String get caseActionNoticeBanTitle => 'Бессрочная блокировка';

  @override
  String get caseActionNoticeBanCooling =>
      'Если обращение не S1, блокировка вступает в силу после 24 часов ожидания. До этого она отображается как запланированная.';

  @override
  String get caseActionNoticeBanImmediate =>
      'Для обращения S1 блокировка вступает в силу сразу.';

  @override
  String get caseActionNoticeSuspendTitle => 'Приостановка аккаунта';

  @override
  String get caseActionNoticeSuspend =>
      'Будущие опубликованные встречи пользователя снимаются с публикации, участники получают уведомление, чаты замораживаются. Аккаунт работает только в ограниченном сеансе.';

  @override
  String get caseActionErrorRule =>
      'Выберите правило, на которое ссылается действие.';

  @override
  String get caseActionErrorReason => 'Укажите основание.';

  @override
  String get caseActionErrorRestriction => 'Выберите ограничение.';

  @override
  String caseActionErrorDuration(int min, int max) {
    return 'Укажите от $min до $max дней.';
  }

  @override
  String get caseActionErrorTitle => 'Действие не применено';

  @override
  String get caseActionError => 'Повторите попытку.';

  @override
  String get caseActionErrorForbidden =>
      'Ваша роль не позволяет применять действия.';

  @override
  String get caseActionErrorClosed => 'Обращение закрыто.';

  @override
  String get caseActionErrorNotRevertible =>
      'Это действие нельзя восстановить.';

  @override
  String get caseActionErrorAlreadyReverted =>
      'Это действие уже восстановлено.';

  @override
  String get caseActionErrorTargetNotFound =>
      'Объект не найден. Возможно, он удалён.';

  @override
  String get caseActionErrorTargetMismatch =>
      'Это действие не подходит для объекта.';

  @override
  String get caseActionErrorConflict =>
      'Встреча изменилась. Обращение обновлено. Изучите его и примените действие снова.';

  @override
  String get caseActionErrorNotFound => 'Обращение не найдено.';

  @override
  String caseActionApplied(String action) {
    return 'Применено: $action.';
  }

  @override
  String caseActionFollowUpFailed(String reason) {
    return 'Первое действие применено, а приостановка нет. $reason';
  }

  @override
  String caseActionFromTo(String start, String end) {
    return 'С $start по $end';
  }

  @override
  String caseActionScheduledFor(String date) {
    return 'Вступит в силу $date';
  }

  @override
  String caseActionEvidence(String ref) {
    return 'Доказательство: $ref';
  }

  @override
  String caseActionAuthorityOrder(String ref) {
    return 'Предписание органа: $ref';
  }

  @override
  String caseActionRejected(String date) {
    return 'Не применено: объект изменился ($date)';
  }

  @override
  String caseActionRestriction(String kind) {
    return 'Ограничение: $kind';
  }

  @override
  String get caseActionRestoreButton => 'Восстановить';

  @override
  String caseActionRestoreSemantics(String action) {
    return 'Восстановить: $action';
  }

  @override
  String get caseInterimDialogApply => 'Применить временную меру';

  @override
  String get caseInterimBannerAction => 'Применить временную меру';

  @override
  String get moderationRuleP1 => 'Насилие, терроризм, экстремизм';

  @override
  String get moderationRuleP2 => 'Разжигание вражды';

  @override
  String get moderationRuleP3 => 'Сепаратизм';

  @override
  String get moderationRuleP4 => 'Пропаганда суицида и наркотиков';

  @override
  String get moderationRuleP5 => 'Порнография и сексуальные услуги';

  @override
  String get moderationRuleP6 => 'Мошенничество и обман';

  @override
  String get moderationRuleP7 => 'Заведомо ложная информация';

  @override
  String get moderationRuleP8 => 'Охраняемые тайны';

  @override
  String get moderationRuleP9 => 'Запрещённая реклама';

  @override
  String get moderationRuleP10 => 'Нераскрытая оплата';

  @override
  String get moderationRuleP11 => 'Политические собрания';

  @override
  String get moderationRuleP12 => 'Травля, угрозы, раскрытие данных';

  @override
  String get moderationRuleP13 => 'Дискриминация';

  @override
  String get moderationRuleP14 => 'Оружие и опасные занятия';

  @override
  String get moderationRuleP15 => 'Спам';

  @override
  String get moderationRuleP16 => 'Выдача себя за другого';

  @override
  String get moderationRuleP17 => 'Обход санкций';

  @override
  String get moderationRuleP18 => 'Несовершеннолетние';

  @override
  String get moderationRuleP19 =>
      'Встреча для знакомств или сексуальных контактов';

  @override
  String get moderationRuleR1 => 'Угроза или опасное поведение';

  @override
  String get moderationRuleR2 => 'Возможно, несовершеннолетний';

  @override
  String get moderationRuleR3 => 'Сексуальный контент или предложение услуг';

  @override
  String get moderationRuleR4 => 'Мошенничество, скрытые деньги, фишинг';

  @override
  String get moderationRuleR5 => 'Незаконный контент';

  @override
  String get moderationRuleR6 => 'Травля или преследование';

  @override
  String get moderationRuleR7 => 'Дискриминация';

  @override
  String get moderationRuleR8 => 'Запрещённая реклама';

  @override
  String get moderationRuleR9 =>
      'Организатор не пришёл или встреча отличается от карточки';

  @override
  String get moderationRuleR10 => 'Систематические неявки участника';

  @override
  String get moderationRuleR11 => 'Спам';

  @override
  String get moderationRuleR12 => 'Выдача себя за другого';

  @override
  String get moderationRuleR13 => 'Моё изображение без согласия';

  @override
  String get moderationRuleR14 => 'Политическое собрание';

  @override
  String get moderationRuleR15 => 'Действие платформы';

  @override
  String get moderationRuleR16 => 'Другое';

  @override
  String get moderationRuleR17 =>
      'Встреча для знакомств или сексуальных контактов';

  @override
  String get caseReplyIntro =>
      'Выберите решение и шаблон, затем отредактируйте текст на языке автора жалобы и отправьте его.';

  @override
  String get caseReplyOutcomeGroup => 'Итог жалобы';

  @override
  String get caseReplyOutcomeActionTakenHint =>
      'Нужно действие по этому обращению.';

  @override
  String get caseReplyOutcomeNoViolationHint =>
      'Автору жалобы сообщат, что нарушение не найдено.';

  @override
  String get caseReplyTemplateLabel => 'Шаблон';

  @override
  String get caseReplyTemplatePlaceholder => 'Выберите шаблон';

  @override
  String get caseReplyTemplatesLoading => 'Загружаем шаблоны';

  @override
  String get caseReplyTemplatesError => 'Не удалось загрузить шаблоны ответа.';

  @override
  String get caseReplyTemplatesRetry => 'Повторить';

  @override
  String get caseReplyTextLabel => 'Текст ответа';

  @override
  String get caseReplyTextHelper =>
      'Автор жалобы увидит этот текст в приложении. Отредактируйте его на языке автора.';

  @override
  String get caseReplyErrorPlaceholder =>
      'Заполните части в фигурных скобках перед отправкой ответа.';

  @override
  String caseReplyErrorTooLong(int max) {
    return 'Ответ длиннее $max символов.';
  }

  @override
  String get caseReplyGroupLabel =>
      'Отправить каждому автору жалобы на этот объект';

  @override
  String caseReplyGroupHelper(int count) {
    return 'В этой группе жалоб: $count. Каждый автор получит ответ, он записывается в каждое обращение.';
  }

  @override
  String get caseReplyBadFaithLabel => 'Отметить как недобросовестную жалобу';

  @override
  String get caseReplyBadFaithHelper =>
      'Повторные необоснованные жалобы на одного пользователя считаются нарушением со стороны автора.';

  @override
  String caseReplyEmailNote(String email) {
    return 'Это жалоба гостя. Ответ уйдёт по электронной почте на $email.';
  }

  @override
  String get caseReplyEmailNoteNoAddress =>
      'Это жалоба гостя. Ответ уйдёт по электронной почте.';

  @override
  String get caseReplyReportedUserNote =>
      'Пользователь, на которого пожаловались, узнаёт о мере только из уведомления о действии, а не из этого ответа.';

  @override
  String get caseReplySubmit => 'Отправить ответ';

  @override
  String get caseReplyErrorTitle => 'Ответ не отправлен';

  @override
  String get caseReplyErrorForbidden =>
      'Ваша роль не позволяет отправлять ответы.';

  @override
  String get caseReplyErrorNotAllowed =>
      'На это обращение сейчас нельзя ответить. Оно обновлено.';

  @override
  String get caseReplyErrorActionRequired =>
      'Для исхода «Принято решение» нужно хотя бы одно действие по обращению. Сначала примените действие или выберите «Нарушение не найдено».';

  @override
  String get caseReplyErrorTemplate => 'Шаблон не найден. Выберите другой.';

  @override
  String get caseReplyErrorClosed => 'Обращение закрыто.';

  @override
  String get caseReplyErrorInvalid =>
      'Ответ заполнен неверно. Проверьте шаблон и текст.';

  @override
  String get caseReplyError => 'Не удалось отправить ответ. Повторите попытку.';

  @override
  String get caseReplySentSnackbar =>
      'Ответ отправлен. Автор жалобы увидит статус в приложении.';

  @override
  String get caseReplySentSnackbarGuest =>
      'Ответ отправлен по электронной почте.';

  @override
  String get caseReplySentSnackbarGroup =>
      'Ответ отправлен каждому автору жалобы на этот объект.';

  @override
  String get caseReplyVisibleInApp =>
      'Автор жалобы видит этот статус и ответ в приложении.';

  @override
  String caseReplySentByEmail(String email) {
    return 'Ответ отправлен по электронной почте на $email.';
  }

  @override
  String get caseReplySentByEmailNoAddress =>
      'Ответ отправлен по электронной почте.';

  @override
  String get caseEventReviewTitle => 'Модерация перед публикацией';

  @override
  String get caseEventReviewPostTitle => 'Модерация после публикации';

  @override
  String get caseEventReviewLoading => 'Загружаем данные модерации встречи';

  @override
  String get caseEventReviewErrorTitle =>
      'Не удалось загрузить данные модерации встречи';

  @override
  String get caseEventReviewErrorDescription =>
      'Причины и сроки по встрече не показаны. Попробуйте ещё раз.';

  @override
  String get caseEventReviewForbidden =>
      'Модерация встречи недоступна для вашей роли.';

  @override
  String get caseEventReviewFactState => 'Состояние встречи';

  @override
  String get caseEventReviewFactReasons => 'Причины модерации';

  @override
  String get caseEventReviewFactRequested => 'Отправлена на модерацию';

  @override
  String get caseEventReviewFactTarget => 'Целевое время решения';

  @override
  String get caseEventReviewFactMaximum => 'Предельное время решения';

  @override
  String get caseEventStateDraft => 'Черновик';

  @override
  String get caseEventStateUnderReview => 'На модерации';

  @override
  String get caseEventStatePublished => 'Опубликована';

  @override
  String get caseEventStateHidden => 'Скрыта';

  @override
  String get caseEventStateCancelled => 'Отменена';

  @override
  String get caseEventStateCompleted => 'Завершена';

  @override
  String get caseEventReasonPilot => 'Пилотная модерация публичной встречи';

  @override
  String get caseEventReasonTwoPerson => 'Публичная встреча на двоих';

  @override
  String get caseEventReasonGenderRestricted => 'Ограничение по полу';

  @override
  String get caseEventReasonStopWordAmbiguous =>
      'Неоднозначное совпадение со стоп-словом';

  @override
  String get caseEventReasonStopWordAutoHidden =>
      'Скрыта после совпадения со стоп-словом';

  @override
  String get caseEventReviewAlwaysTitle => 'Всегда на модерации';

  @override
  String get caseEventReviewAlwaysMessage =>
      'Публичные встречи на двоих, встречи с ограничением по полу и неоднозначные совпадения со стоп-словами остаются на модерации и через 24 часа, в том числе у опытных организаторов.';

  @override
  String get caseEventReviewFlaggedTitle =>
      'Одобрена автоматически, отмечена для модерации после публикации';

  @override
  String get caseEventReviewFlaggedMessage =>
      'Решение не принято вовремя, встреча опубликована. Оставьте её опубликованной, чтобы закрыть эту модерацию, или примените меру в разделе «Принятые меры».';

  @override
  String get caseEventReviewPublishedTitle => 'Опубликована за это время';

  @override
  String get caseEventReviewPublishedMessage =>
      'Встреча больше не ждёт решения. Проверьте её после публикации: примените меру в разделе «Принятые меры».';

  @override
  String get caseEventReviewApprove => 'Одобрить встречу';

  @override
  String get caseEventReviewDecline => 'Отклонить встречу';

  @override
  String get caseEventReviewKeep => 'Оставить опубликованной';

  @override
  String get caseEventReviewApproveTitle => 'Одобрить встречу';

  @override
  String get caseEventReviewApproveDescription =>
      'Встреча будет опубликована, организатор получит уведомление. Правило и причина необязательны.';

  @override
  String get caseEventReviewApproveSubmit => 'Одобрить встречу';

  @override
  String get caseEventReviewDeclineTitle => 'Отклонить встречу';

  @override
  String get caseEventReviewDeclineDescription =>
      'Встреча вернётся в черновики, организатор получит уведомление. Правило и причина обязательны.';

  @override
  String get caseEventReviewDeclineSubmit => 'Отклонить встречу';

  @override
  String get caseEventReviewKeepTitle => 'Закрыть модерацию после публикации';

  @override
  String get caseEventReviewKeepDescription =>
      'Встреча остаётся опубликованной, меры не применяются. Правило и причина необязательны.';

  @override
  String get caseEventReviewKeepSubmit => 'Оставить опубликованной';

  @override
  String get caseAppealTitle => 'Апелляция';

  @override
  String get caseAppealNoText => 'Пользователь не добавил текст к апелляции.';

  @override
  String get caseAppealFactSubject => 'Оспариваемое решение';

  @override
  String get caseAppealFactDecidedBy => 'Решение принял';

  @override
  String get caseAppealDecidedByNone => 'Не сотрудник (автоматически)';

  @override
  String get caseAppealFactTarget => 'Целевое время решения';

  @override
  String get caseAppealFactMaximum => 'Предельное время решения';

  @override
  String get caseAppealFactOutcome => 'Итог апелляции';

  @override
  String get caseAppealSubjectCaseReply => 'Ответ на жалобу';

  @override
  String get caseAppealSubjectModerationDecision => 'Решение модерации';

  @override
  String get caseAppealSubjectAutomatedDecision => 'Автоматическое решение';

  @override
  String get caseAppealOutcomeUpheld => 'Удовлетворена';

  @override
  String get caseAppealOutcomeRejected => 'Отклонена';

  @override
  String get caseAppealOutcomeResolved => 'Рассмотрена';

  @override
  String get caseAppealDecideButton => 'Решить по апелляции';

  @override
  String get caseAppealOpenOriginal => 'Открыть исходное обращение';

  @override
  String get caseAppealDialogTitle => 'Решение по апелляции';

  @override
  String get caseAppealDialogDescription =>
      'Если апелляция удовлетворена, мера сразу отменяется, пользователь получает уведомление. Если отклонена, мера остаётся. Ответ отправляется пользователю.';

  @override
  String get caseAppealOutcomeGroup => 'Решение по апелляции';

  @override
  String get caseAppealOutcomeUpheldHint =>
      'Оспариваемая мера отменяется сразу.';

  @override
  String get caseAppealOutcomeRejectedHint => 'Оспариваемая мера остаётся.';

  @override
  String get caseAppealReasonHelper =>
      'Факты, на которые вы опирались. Они сохраняются вместе с отменой меры.';

  @override
  String get caseAppealReplyHelper =>
      'Пользователь увидит этот текст в приложении. Отредактируйте его на языке пользователя.';

  @override
  String get caseAppealSubmit => 'Отправить решение';

  @override
  String get caseAppealErrorTemplateMissing => 'Выберите шаблон.';

  @override
  String get caseAppealErrorTextMissing => 'Напишите текст ответа.';

  @override
  String get caseAppealErrorTitle => 'Решение по апелляции не принято';

  @override
  String get caseAppealErrorForbidden =>
      'Ваша роль не позволяет решать апелляции.';

  @override
  String caseAppealErrorPause(String time) {
    return 'Это апелляция на ваше собственное решение. Решить по ней можно с $time, чтобы её рассмотрели отдельно.';
  }

  @override
  String get caseAppealErrorPauseNoTime =>
      'Это апелляция на ваше собственное решение. Решить по ней пока нельзя.';

  @override
  String get caseAppealErrorNotAnAppeal =>
      'Это обращение сейчас нельзя решить как апелляцию. Оно перезагружено.';

  @override
  String get caseAppealErrorClosed =>
      'По апелляции уже принято решение. Обращение перезагружено.';

  @override
  String get caseAppealError =>
      'Не удалось решить по апелляции. Попробуйте ещё раз.';

  @override
  String get caseAppealDecidedUpheld =>
      'Апелляция удовлетворена. Мера отменена, пользователь получил ответ.';

  @override
  String get caseAppealDecidedRejected =>
      'Апелляция отклонена. Пользователь получил ответ.';

  @override
  String get caseAutomatedTitle => 'Автоматические решения';

  @override
  String get caseAutomatedIntro =>
      'Меры, которые система применила к пользователю по подсчёту жалоб и приглашений. Отмена вступает в силу сразу.';

  @override
  String get caseAutomatedNoUser =>
      'Пользователь этого обращения неизвестен, поэтому автоматические решения не показаны.';

  @override
  String get caseAutomatedLoading => 'Загрузка автоматических решений';

  @override
  String get caseAutomatedErrorTitle =>
      'Не удалось загрузить автоматические решения';

  @override
  String get caseAutomatedErrorDescription =>
      'Список не показан. Попробуйте ещё раз.';

  @override
  String get caseAutomatedForbidden =>
      'Автоматические решения недоступны для вашей роли.';

  @override
  String get caseAutomatedEmpty =>
      'Система не применяла к этому пользователю автоматических решений.';

  @override
  String get caseAutomatedListLabel => 'Автоматические решения пользователя';

  @override
  String get caseAutomatedTypeApprovalOnlyJoining =>
      'Вступление только по одобрению';

  @override
  String get caseAutomatedTypeInvitationCooldown => 'Пауза в приглашениях';

  @override
  String get caseAutomatedTypeEventAutoHide => 'Встреча скрыта автоматически';

  @override
  String caseAutomatedLine(String type, String status) {
    return '$type: $status';
  }

  @override
  String get caseAutomatedStatusApplied => 'действует';

  @override
  String get caseAutomatedStatusLifted => 'отменено';

  @override
  String caseAutomatedMetricPercent(int value, int threshold) {
    return '$value % при пороге $threshold %';
  }

  @override
  String caseAutomatedMetricCount(int value, int threshold) {
    return '$value при пороге $threshold';
  }

  @override
  String caseAutomatedEnds(String time) {
    return 'Заканчивается $time';
  }

  @override
  String caseAutomatedLiftedByAppeal(String time) {
    return 'Отменено $time по удовлетворённой апелляции';
  }

  @override
  String caseAutomatedLiftedByModerator(String time) {
    return 'Отменено $time модератором';
  }

  @override
  String get caseAutomatedLift => 'Отменить';

  @override
  String caseAutomatedLiftSemantics(String type) {
    return 'Отменить: $type';
  }

  @override
  String get caseAutomatedLiftTitle => 'Отмена автоматического решения';

  @override
  String get caseAutomatedLiftDescription =>
      'Мера сразу прекращается, пользователь получает уведомление. Правило и причина обязательны.';

  @override
  String get caseAutomatedLiftSubmit => 'Отменить решение';

  @override
  String get caseAutomatedErrorAlreadyLifted =>
      'Это автоматическое решение уже отменено.';

  @override
  String get caseAutomatedErrorNotFound => 'Автоматическое решение не найдено.';

  @override
  String inviteFileHeading(String sender) {
    return 'Приглашения: $sender';
  }

  @override
  String get inviteFileStatusOpen => 'Открыт';

  @override
  String get inviteFileStatusDecided => 'Решён';

  @override
  String get inviteFileStatusReplied => 'Заявители получили ответ';

  @override
  String get inviteFileStatusClosed => 'Закрыт';

  @override
  String get inviteFileDecisionNoViolation => 'Нарушения нет';

  @override
  String get inviteFileDecisionWarning => 'Предупреждение';

  @override
  String get inviteFileDecisionCooldown => 'Пауза в приглашениях';

  @override
  String get inviteFileSectionOverview => 'Файл';

  @override
  String get inviteFileFactSender => 'Отправитель';

  @override
  String get inviteFileFactOpened => 'Открыт';

  @override
  String get inviteFileFactReports => 'Жалобы';

  @override
  String get inviteFileFactNearestDue => 'Ближайший юридический срок';

  @override
  String get inviteFileFactDecision => 'Решение';

  @override
  String get inviteFileFactDecidedAt => 'Решено';

  @override
  String get inviteFileOpenProfile => 'Открыть профиль отправителя';

  @override
  String get inviteFileSectionHistory => 'История приглашений отправителя';

  @override
  String get inviteFileFactSentTotal => 'Отправлено приглашений';

  @override
  String get inviteFileFactSentMonth => 'Отправлено за 30 дней';

  @override
  String get inviteFileFactReportedMonth => 'Жалоб за 30 дней';

  @override
  String get inviteFileCooldownsLabel => 'Паузы в приглашениях';

  @override
  String get inviteFileCooldownsEmpty => 'Прежних пауз не было.';

  @override
  String inviteFileCooldownLine(String source, String state) {
    return 'Пауза: $source ($state)';
  }

  @override
  String get inviteFileCooldownSourceAutomated => 'автоматическая';

  @override
  String get inviteFileCooldownSourceModerator => 'модератор';

  @override
  String get inviteFileCooldownActive => 'действует';

  @override
  String get inviteFileCooldownEnded => 'закончилась';

  @override
  String inviteFileCooldownPeriod(String from, String until) {
    return 'С $from до $until';
  }

  @override
  String get inviteFileSectionRestrictions => 'Прежние ограничения';

  @override
  String get inviteFileRestrictionsLabel => 'Прежние ограничения отправителя';

  @override
  String get inviteFileRestrictionsEmpty => 'Прежних ограничений нет.';

  @override
  String get inviteFileSectionReports => 'Жалобы в этом файле';

  @override
  String get inviteFileReportsNote =>
      'Одно решение даёт ответ каждому заявителю. Отправитель не видит, кто пожаловался.';

  @override
  String get inviteFileReportsTableLabel => 'Жалобы файла приглашений';

  @override
  String get inviteFileReportsEmptyTitle => 'В файле нет жалоб';

  @override
  String get inviteFileReportsEmptyDescription => 'В файле нет жалоб.';

  @override
  String get inviteFileSectionDecision => 'Решение';

  @override
  String get inviteFileDecideButton => 'Принять решение';

  @override
  String get inviteFileDecisionDecided =>
      'Файл решён. Новая жалоба откроет новый файл.';

  @override
  String get inviteFileDecisionReadOnly =>
      'Ваша роль может читать файл, но не принимать решение.';

  @override
  String get inviteFileAutomatedTitle => 'Автоматическая пауза уже действует';

  @override
  String inviteFileAutomatedMessage(String until) {
    return 'Третья жалоба за 30 дней запустила паузу до $until. «Пауза в приглашениях» подтверждает её без второго действия, заявители получают только ответ «Принятые меры».';
  }

  @override
  String get inviteFileDialogTitle => 'Решение по файлу приглашений';

  @override
  String get inviteFileDialogDescription =>
      'Одно решение для всех жалоб в файле. Каждый заявитель получает ответ, отправитель не узнаёт, кто пожаловался.';

  @override
  String get inviteFileDecisionGroup => 'Решение по файлу';

  @override
  String get inviteFileHintNoViolation =>
      'Заявителям сообщают, что нарушения не найдено. Отправителя не уведомляют.';

  @override
  String get inviteFileHintWarning =>
      'Отправитель получает предупреждение без имён заявителей и приглашений.';

  @override
  String get inviteFileHintCooldown =>
      'Отправитель не сможет отправлять приглашения выбранное число дней.';

  @override
  String get inviteFileDaysLabel => 'Пауза, дней';

  @override
  String get inviteFileDaysHelper => 'От 7 до 30 дней.';

  @override
  String get inviteFileErrorDays => 'Введите целое число от 7 до 30.';

  @override
  String get inviteFileConfirmAutomated =>
      'Автоматическая пауза остаётся как есть. Второе действие не создаётся.';

  @override
  String get inviteFileReasonHelper =>
      'Факты для уведомления отправителя. Не называйте заявителей.';

  @override
  String get inviteFileTemplateHelper =>
      'Заявители получат этот ответ. В нём только «Принятые меры» или «Нарушение не найдено».';

  @override
  String get inviteFileTemplatePreview => 'Ответ каждому заявителю';

  @override
  String get inviteFileSubmit => 'Отправить решение';

  @override
  String get inviteFileErrorTemplate => 'Выберите шаблон.';

  @override
  String get inviteFileErrorTitle => 'Файл не решён';

  @override
  String get inviteFileErrorForbidden =>
      'Ваша роль не позволяет принимать решения по файлам приглашений.';

  @override
  String get inviteFileErrorAlreadyDecided =>
      'Этот файл уже решён. Он перезагружен.';

  @override
  String get inviteFileErrorDuration => 'Пауза должна длиться от 7 до 30 дней.';

  @override
  String get inviteFileErrorNotFound => 'Файл приглашений не найден.';

  @override
  String get inviteFileError =>
      'Не удалось отправить решение. Попробуйте ещё раз.';

  @override
  String get inviteFileDecidedSnackbar =>
      'Файл решён. Каждый заявитель получил ответ.';

  @override
  String get inviteFileNotFoundTitle => 'Файл приглашений не найден';

  @override
  String get inviteFileNotFoundDescription =>
      'Возможно, файл удалён. Вернитесь в очередь.';

  @override
  String get caseActionSuspectedMinorLabel =>
      'Подозрение на несовершеннолетнего';

  @override
  String get caseActionSuspectedMinorHelper =>
      'Запускает проверку возраста на 7 дней. Встречи пользователя снимаются с публикации. Если пользователь не опровергнет, аккаунт будет удалён, а номер телефона помечен на 30 дней.';

  @override
  String caseAgeCheckDue(String date) {
    return 'Проверка возраста до $date';
  }

  @override
  String get caseAgeCheckEffects =>
      'Пока идёт проверка, встречи пользователя сняты с публикации. Подтверждённый несовершеннолетний или отсутствие решения за 7 дней: аккаунт удаляется, номер телефона помечается на 30 дней.';

  @override
  String get caseAgeCheckOutcomeRefuted =>
      'Проверка возраста: опровергнуто. Аккаунт восстановлен.';

  @override
  String get caseAgeCheckOutcomeConfirmed =>
      'Проверка возраста: несовершеннолетний подтверждён. Аккаунт удалён, номер телефона помечен на 30 дней.';

  @override
  String caseAgeCheckOutcomeExpired(String date) {
    return 'Проверка возраста: решения не было до $date. Аккаунт удалён, номер телефона помечен на 30 дней.';
  }

  @override
  String get caseAgeCheckButton => 'Записать итог проверки';

  @override
  String caseAgeCheckSemantics(String action) {
    return 'Записать итог проверки возраста: $action';
  }

  @override
  String get caseAgeCheckDialogTitle => 'Итог проверки возраста';

  @override
  String get caseAgeCheckDialogDescription =>
      '«Опровергнуто» восстанавливает аккаунт. «Несовершеннолетний подтверждён» удаляет его и помечает номер телефона на 30 дней.';

  @override
  String get caseAgeCheckOutcomeLabel => 'Итог';

  @override
  String get caseAgeCheckOutcomePlaceholder => 'Выберите итог';

  @override
  String get caseAgeCheckRefuted => 'Опровергнуто';

  @override
  String get caseAgeCheckConfirmedMinor => 'Несовершеннолетний подтверждён';

  @override
  String get caseAgeCheckSubmit => 'Записать итог';

  @override
  String caseAgeCheckRecorded(String outcome) {
    return 'Итог проверки возраста записан: $outcome.';
  }

  @override
  String get caseAgeCheckErrorTitle => 'Итог не записан';

  @override
  String get caseAgeCheckError => 'Повторите попытку чуть позже.';

  @override
  String get caseAgeCheckErrorForbidden =>
      'Ваша роль не позволяет записывать итог проверки возраста.';

  @override
  String get caseAgeCheckErrorNotPending =>
      'Итог этой проверки уже записан, или проверка завершилась. Обращение перезагружено.';

  @override
  String get caseAgeCheckErrorNotFound => 'Это приостановление не найдено.';

  @override
  String get caseAgeCheckExpiredLabel => 'Срок истёк';

  @override
  String get queueAgeReviews => 'Проверки возраста';

  @override
  String get ageReviewsTitle => 'Проверки возраста';

  @override
  String get ageReviewsTableLabel =>
      'Проверки возраста: повторные регистрации с другой датой рождения';

  @override
  String get ageReviewsDescription =>
      'Повторные попытки зарегистрироваться с другой датой рождения, пока личность помечена. Даты видны только сотрудникам.';

  @override
  String get ageReviewsFilterAll => 'Все';

  @override
  String get ageReviewStatusOpen => 'Открыта';

  @override
  String get ageReviewStatusRefused => 'Отказ сохранён';

  @override
  String get ageReviewStatusAllowed => 'Регистрация разрешена';

  @override
  String get ageReviewsColumnAttempted => 'Новая дата рождения';

  @override
  String get ageReviewsColumnFirst => 'Первая дата рождения';

  @override
  String get ageReviewsColumnReceived => 'Получена';

  @override
  String get ageReviewsColumnFlaggedUntil => 'Пометка до';

  @override
  String get ageReviewsColumnStatus => 'Статус';

  @override
  String get ageReviewsColumnDecision => 'Решение';

  @override
  String get ageReviewsEmptyTitle => 'Нет проверок возраста';

  @override
  String get ageReviewsEmptyDescription =>
      'Никто не пытался зарегистрироваться повторно с другой датой рождения.';

  @override
  String get ageReviewsEmptyFilteredDescription =>
      'Нет проверок с этим статусом.';

  @override
  String get ageReviewsErrorTitle => 'Проверки возраста не загрузились';

  @override
  String get ageReviewsErrorDescription => 'Повторите попытку чуть позже.';

  @override
  String get ageReviewsDateErased => 'Стёрта';

  @override
  String ageReviewDecidedBy(String name, String date, String note) {
    return '$name, $date: $note';
  }

  @override
  String get ageReviewKeepRefusal => 'Сохранить отказ';

  @override
  String get ageReviewAllowRegistration => 'Разрешить регистрацию';

  @override
  String ageReviewKeepSemantics(String date) {
    return 'Сохранить отказ по попытке от $date';
  }

  @override
  String ageReviewAllowSemantics(String date) {
    return 'Разрешить регистрацию по попытке от $date';
  }

  @override
  String get ageReviewKeepTitle => 'Сохранить отказ';

  @override
  String get ageReviewKeepDescription =>
      'Пометка личности на 30 дней остаётся. Решение сохраняется с вашей заметкой, изменить его нельзя.';

  @override
  String get ageReviewAllowTitle => 'Разрешить регистрацию';

  @override
  String get ageReviewAllowDescription =>
      'Пометка личности снимается, человек сможет зарегистрироваться снова. Решение сохраняется с вашей заметкой, изменить его нельзя.';

  @override
  String get ageReviewNoteLabel => 'Заметка';

  @override
  String get ageReviewNoteHelper =>
      'Почему вы приняли это решение. От 5 до 500 символов.';

  @override
  String get ageReviewNoteError => 'Напишите заметку от 5 до 500 символов.';

  @override
  String get ageReviewErrorTitle => 'Решение не сохранено';

  @override
  String get ageReviewError => 'Повторите попытку чуть позже.';

  @override
  String get ageReviewErrorForbidden =>
      'Ваша роль не позволяет решать проверки возраста.';

  @override
  String get ageReviewErrorAlreadyDecided =>
      'По этой проверке уже есть решение. Список перезагружен.';

  @override
  String get ageReviewErrorNotFound =>
      'Эта проверка не найдена. Список перезагружен.';

  @override
  String get ageReviewDecidedKept => 'Отказ сохранён.';

  @override
  String get ageReviewDecidedAllowed => 'Регистрация разрешена.';

  @override
  String get queueRegisterCase => 'Зарегистрировать обращение';

  @override
  String get registerCaseTitle => 'Регистрация обращения';

  @override
  String get registerCaseDescription =>
      'Введите жалобу гостя, пришедшую по e-mail, или то, что вы нашли сами. Обращение попадёт в очередь с законным сроком.';

  @override
  String get registerCaseSubmit => 'Зарегистрировать';

  @override
  String get registerCaseConfirm => 'Подтвердить';

  @override
  String get registerCaseKindGroup => 'Вид обращения';

  @override
  String get registerCaseKindGuest => 'Жалоба гостя по e-mail';

  @override
  String get registerCaseKindGuestHint =>
      'Срок в 20 дней считается со времени получения письма.';

  @override
  String get registerCaseKindStaff => 'Обнаружено сотрудником';

  @override
  String get registerCaseKindStaffHint =>
      'Например, подозрение на несовершеннолетнего. Заявителю ответ не отправляется.';

  @override
  String get registerCaseStaffNote =>
      'Обращение принято сейчас и не имеет заявителя, поэтому ответ не отправляется.';

  @override
  String get registerCaseEmailLabel => 'E-mail гостя';

  @override
  String get registerCaseEmailHelper => 'Адрес, с которого пришла жалоба.';

  @override
  String get registerCaseErrorEmail => 'Введите корректный адрес e-mail.';

  @override
  String get registerCaseReceivedDateLabel => 'Дата получения';

  @override
  String get registerCaseReceivedTimeLabel => 'Время получения';

  @override
  String get registerCaseReceivedHelper => 'Когда пришло письмо. Не в будущем.';

  @override
  String get registerCaseErrorReceivedAt =>
      'Время получения не может быть в будущем.';

  @override
  String get registerCaseTargetTypeLabel => 'Объект';

  @override
  String get registerCaseTargetIdLabel => 'ID объекта';

  @override
  String get registerCaseTargetIdHelper =>
      'Идентификатор встречи, профиля, фото, сообщения или приглашения.';

  @override
  String get registerCaseErrorTargetId => 'Введите ID объекта (UUID).';

  @override
  String get registerCaseErrorTargetNotFound => 'Такой объект не найден.';

  @override
  String get registerCaseCategoryLabel => 'Категория';

  @override
  String get registerCaseCategoryPlaceholder => 'Выберите категорию';

  @override
  String get registerCaseCategoryHelper => 'Одна из категорий жалоб R1–R17.';

  @override
  String get registerCaseErrorCategory => 'Выберите категорию.';

  @override
  String get registerCaseErrorCategoryNotAllowed =>
      'Эта категория не подходит для обращения.';

  @override
  String get registerCaseDescriptionLabel => 'Описание';

  @override
  String get registerCaseDescriptionHelper =>
      'Что написал гость или что вы обнаружили.';

  @override
  String registerCaseErrorDescription(int min, int max) {
    return 'Напишите от $min до $max символов.';
  }

  @override
  String get registerCaseErrorTitle => 'Обращение не зарегистрировано';

  @override
  String get registerCaseError => 'Повторите попытку чуть позже.';

  @override
  String get registerCaseErrorForbidden =>
      'Ваша роль не позволяет регистрировать обращения.';

  @override
  String get registerCaseErrorInvalid =>
      'Исправьте адрес e-mail, время получения и описание.';

  @override
  String registerCaseRegistered(String number, String due) {
    return 'Обращение $number зарегистрировано. Законный срок: $due.';
  }

  @override
  String get casePoliceSection => 'Заявление в полицию';

  @override
  String get casePoliceLabel => 'Заявления в полицию по обращению';

  @override
  String get casePoliceNone =>
      'По этому обращению заявление в полицию не записано.';

  @override
  String get casePoliceImmutable => 'Записи нельзя изменить или удалить.';

  @override
  String get casePoliceRecordButton => 'Записать заявление в полицию';

  @override
  String casePoliceEntry(String reference) {
    return 'Заявление $reference';
  }

  @override
  String casePoliceReportedAt(String time) {
    return 'Заявлено в полицию $time';
  }

  @override
  String casePoliceNote(String note) {
    return 'Примечание: $note';
  }

  @override
  String get casePoliceDialogTitle => 'Запись заявления в полицию';

  @override
  String get casePoliceDialogDescription =>
      'Для достоверно известного преступления по ст. 434 УК: подготовленного или совершённого тяжкого преступления против половой неприкосновенности несовершеннолетнего, особо тяжкого преступления или подготовленного теракта. Заявление подаётся вне панели администратора без промедления; запишите здесь его номер и время. Запись нельзя изменить или удалить.';

  @override
  String get casePoliceRefLabel => 'Номер заявления';

  @override
  String get casePoliceRefHelper =>
      'Номер или отметка, которые выдала полиция. До 200 символов.';

  @override
  String get casePoliceErrorRef => 'Введите номер заявления, до 200 символов.';

  @override
  String get casePoliceDateLabel => 'Дата заявления';

  @override
  String get casePoliceTimeLabel => 'Время заявления';

  @override
  String get casePoliceConfirm => 'Подтвердить';

  @override
  String get casePoliceErrorReportedAt =>
      'Время заявления не может быть в будущем.';

  @override
  String get casePoliceNoteLabel => 'Примечание (необязательно)';

  @override
  String get casePoliceNoteHelper => 'До 1000 символов.';

  @override
  String get casePoliceErrorNote => 'Примечание длиннее 1000 символов.';

  @override
  String get casePoliceSubmit => 'Записать заявление';

  @override
  String get casePoliceErrorTitle => 'Заявление не записано';

  @override
  String get casePoliceError => 'Повторите попытку чуть позже.';

  @override
  String get casePoliceErrorForbidden =>
      'Ваша роль не позволяет записывать заявления в полицию.';

  @override
  String get casePoliceErrorNotFound => 'Обращение не найдено.';

  @override
  String get casePoliceErrorInvalid =>
      'Исправьте номер заявления, время и примечание.';

  @override
  String get casePoliceRecorded => 'Заявление в полицию записано.';

  @override
  String get staffAlertsTitle => 'Оповещения';

  @override
  String get staffAlertsTableLabel =>
      'Оповещения персонала: сроки, предупреждение о числе пользователей, инциденты и действия экстренного администратора';

  @override
  String get staffAlertsDescription =>
      'Оповещения о 80 % срока, раннее предупреждение о числе пользователей, отсчёт по инцидентам и действия экстренного администратора; новые сверху.';

  @override
  String get staffAlertsFilterAll => 'Все';

  @override
  String staffAlertsFilterUnread(int count) {
    return 'Непрочитанные ($count)';
  }

  @override
  String get staffAlertsColumnType => 'Тип';

  @override
  String get staffAlertsColumnAlert => 'Оповещение';

  @override
  String get staffAlertsColumnReceived => 'Получено';

  @override
  String get staffAlertsColumnStatus => 'Статус';

  @override
  String get staffAlertsColumnActions => 'Действия';

  @override
  String get staffAlertUnread => 'Не прочитано';

  @override
  String get staffAlertRead => 'Прочитано';

  @override
  String get staffAlertsEmptyTitle => 'Оповещений нет';

  @override
  String get staffAlertsEmptyUnreadTitle => 'Непрочитанных оповещений нет';

  @override
  String get staffAlertsEmptyDescription =>
      'Здесь появятся оповещения о сроках и инцидентах.';

  @override
  String get staffAlertsErrorTitle => 'Не удалось загрузить оповещения';

  @override
  String get staffAlertsErrorDescription => 'Повторите через минуту.';

  @override
  String get staffAlertTypeCaseDeadline80 => 'Обращение на 80 % срока';

  @override
  String get staffAlertTypeCaseOverdue => 'Срок обращения истёк';

  @override
  String get staffAlertTypeEmergencyAdminActivity =>
      'Действия экстренного администратора';

  @override
  String get staffAlertTypeDailyUsersThreshold =>
      'Предупреждение о числе пользователей';

  @override
  String get staffAlertTypeIncidentRegistered => 'Инцидент зарегистрирован';

  @override
  String get staffAlertTypeIncidentDeadline75 => 'Инцидент на 75 % срока';

  @override
  String get staffAlertTypeIncidentOverdue => 'Срок по инциденту истёк';

  @override
  String get staffAlertTypeDeletionDueSoon => 'Скоро срок удаления';

  @override
  String get staffAlertTypeStaffAccountLocked => 'Учётная запись заблокирована';

  @override
  String get staffAlertTypeAgeReviewQueued => 'Ожидает проверка возраста';

  @override
  String get staffAlertTypeAuditChainMismatch => 'Сбой проверки журнала';

  @override
  String get staffAlertTypeUnknown => 'Оповещение';

  @override
  String get staffAlertOpenCase => 'Открыть обращение';

  @override
  String get staffAlertOpenCaseGroup => 'Открыть группу обращений';

  @override
  String get staffAlertOpenIncident => 'Открыть инцидент';

  @override
  String get staffAlertOpenUser => 'Открыть пользователя';

  @override
  String get staffAlertOpenUserCount => 'Открыть счётчик пользователей';

  @override
  String get staffAlertOpenAgeReviews => 'Открыть проверки возраста';

  @override
  String staffAlertOpenSemantics(String title) {
    return 'Открыть оповещение: $title';
  }

  @override
  String get staffAlertMarkRead => 'Отметить прочитанным';

  @override
  String staffAlertMarkReadSemantics(String title) {
    return 'Отметить прочитанным: $title';
  }

  @override
  String get staffAlertErrorForbidden =>
      'Ваша роль не позволяет открывать оповещения.';

  @override
  String get staffAlertErrorNotFound => 'Оповещение не найдено.';

  @override
  String get staffAlertError =>
      'Не удалось отметить оповещение прочитанным. Повторите попытку.';

  @override
  String get queueStaffAlerts => 'Оповещения';

  @override
  String get queueStopWords => 'Стоп-слова';

  @override
  String get stopWordsTitle => 'Стоп-слова';

  @override
  String get stopWordsTableLabel =>
      'Стоп-слова: термины, по которым встречи отбираются до публикации';

  @override
  String get stopWordsDescription =>
      'Термины на казахском, русском и английском, по которым встречи отбираются до публикации. Явное совпадение отклоняет публикацию со ссылкой на правило P19, неоднозначное отправляет встречу на рассмотрение.';

  @override
  String get stopWordsFilterAll => 'Все';

  @override
  String get stopWordsAdd => 'Добавить термин';

  @override
  String get stopWordsColumnTerm => 'Термин';

  @override
  String get stopWordsColumnLanguage => 'Язык';

  @override
  String get stopWordsColumnSeverity => 'Строгость';

  @override
  String get stopWordsColumnAdded => 'Добавлено';

  @override
  String get stopWordsColumnUpdated => 'Изменено';

  @override
  String get stopWordsColumnActions => 'Действия';

  @override
  String stopWordActionsSemantics(String term) {
    return 'Действия с термином $term';
  }

  @override
  String get stopWordsEmptyTitle => 'Стоп-слов нет';

  @override
  String get stopWordsEmptyDescription => 'Нет терминов по этим фильтрам.';

  @override
  String get stopWordsEmptyUnfilteredDescription =>
      'В списке пока нет терминов.';

  @override
  String get stopWordsErrorTitle => 'Стоп-слова не загрузились';

  @override
  String get stopWordsErrorDescription => 'Попробуйте ещё раз чуть позже.';

  @override
  String get stopWordLanguageKk => 'Казахский';

  @override
  String get stopWordLanguageRu => 'Русский';

  @override
  String get stopWordLanguageEn => 'Английский';

  @override
  String get stopWordSeverityClear => 'Явное';

  @override
  String get stopWordSeverityAmbiguous => 'Неоднозначное';

  @override
  String get stopWordSeverityClearHint =>
      'Совпадение отклоняет публикацию со ссылкой на правило P19.';

  @override
  String get stopWordSeverityAmbiguousHint =>
      'Совпадение отправляет встречу на рассмотрение.';

  @override
  String stopWordDateBy(String date, String name) {
    return '$date, $name';
  }

  @override
  String get stopWordTermLabel => 'Термин';

  @override
  String get stopWordTermHelper => 'От 1 до 100 символов.';

  @override
  String get stopWordTermError => 'Напишите термин от 1 до 100 символов.';

  @override
  String get stopWordLanguageLabel => 'Язык';

  @override
  String get stopWordSeverityLabel => 'Строгость';

  @override
  String get stopWordAddTitle => 'Добавить стоп-слово';

  @override
  String get stopWordAddDescription =>
      'Явное совпадение отклоняет публикацию со ссылкой на правило P19. Неоднозначное отправляет встречу на рассмотрение. Изменение сохраняется с вашим именем.';

  @override
  String get stopWordAddSubmit => 'Добавить';

  @override
  String get stopWordAdded => 'Стоп-слово добавлено.';

  @override
  String get stopWordEdit => 'Изменить';

  @override
  String stopWordEditSemantics(String term) {
    return 'Изменить термин $term';
  }

  @override
  String get stopWordEditTitle => 'Изменить стоп-слово';

  @override
  String get stopWordEditDescription =>
      'Измените термин или его строгость, например если сработало на допустимый текст. Язык остаётся прежним. Изменение сохраняется с вашим именем.';

  @override
  String get stopWordEditSubmit => 'Сохранить';

  @override
  String get stopWordEditUnchanged => 'Сначала измените термин или строгость.';

  @override
  String get stopWordSaved => 'Стоп-слово сохранено.';

  @override
  String get stopWordReasonOptionalLabel => 'Причина (необязательно)';

  @override
  String get stopWordReasonOptionalHelper =>
      'Почему вы это меняете. От 5 до 1000 символов.';

  @override
  String get stopWordReasonOptionalError =>
      'Напишите причину от 5 до 1000 символов или оставьте поле пустым.';

  @override
  String get stopWordRemove => 'Удалить';

  @override
  String stopWordRemoveSemantics(String term) {
    return 'Удалить термин $term';
  }

  @override
  String get stopWordRemoveTitle => 'Убрать из отбора';

  @override
  String stopWordRemoveDescription(String term) {
    return 'Термин «$term» перестанет использоваться при отборе. Удаление сохраняется с вашей причиной, его нельзя изменить или стереть.';
  }

  @override
  String get stopWordRemoveSubmit => 'Удалить';

  @override
  String get stopWordReasonLabel => 'Причина';

  @override
  String get stopWordReasonHelper =>
      'Почему вы удаляете термин. От 5 до 1000 символов.';

  @override
  String get stopWordReasonError => 'Напишите причину от 5 до 1000 символов.';

  @override
  String get stopWordRemoved => 'Термин удалён.';

  @override
  String get stopWordErrorTitle => 'Изменение не сохранено';

  @override
  String get stopWordError => 'Попробуйте ещё раз чуть позже.';

  @override
  String get stopWordErrorForbidden => 'Ваша роль не может менять стоп-слова.';

  @override
  String get stopWordErrorDuplicate =>
      'Этот термин уже есть в списке для этого языка.';

  @override
  String get stopWordErrorNotFound => 'Этот термин не найден. Список обновлён.';

  @override
  String get stopWordErrorArchived =>
      'Этот термин уже удалён. Список обновлён.';

  @override
  String get webPushPromptTitle => 'Оповещения о сроках в браузере';

  @override
  String get webPushPromptDescription =>
      'Когда по обращению истекает 80 % законного срока, вам придут письмо и уведомление в браузере, даже если эта вкладка не на переднем плане. Далее браузер запросит разрешение.';

  @override
  String get webPushAllow => 'Разрешить уведомления';

  @override
  String get webPushNotNow => 'Не сейчас';

  @override
  String get webPushOffTitle => 'Уведомления в браузере выключены';

  @override
  String get webPushOffUnsupported =>
      'Этот браузер не показывает push-уведомления. Оповещения ниже и счётчик в боковом меню работают, а оповещение о 80 % срока также приходит на почту.';

  @override
  String get webPushOffDenied =>
      'Уведомления для этого сайта заблокированы. Чтобы включить их, откройте настройки сайта в браузере (значок рядом с адресом), разрешите уведомления для этого сайта и обновите страницу.';

  @override
  String get webPushOffDismissed =>
      'Включите их, чтобы получать оповещение, когда по обращению истекает 80 % срока, а эта вкладка открыта в фоне.';

  @override
  String get webPushOffFailed =>
      'Уведомления разрешены, но этот браузер не удалось зарегистрировать. Оповещения ниже и счётчик работают.';

  @override
  String get webPushTryAgain => 'Повторить';

  @override
  String get userActionCaseDescription =>
      'Открыто сотрудником из профиля пользователя для применения меры модерации.';

  @override
  String get moderationErrorDateTimeRequired => 'Укажите дату и время.';

  @override
  String get caseDeadlineWasDue => 'Срок был';

  @override
  String get caseReporterNone => 'Без заявителя';

  @override
  String get caseReporterStaff => 'Сотрудник';

  @override
  String get caseSectionStaffReport => 'Обнаружено сотрудником';

  @override
  String get caseFactRegisteredBy => 'Зарегистрировал';

  @override
  String get inviteFilePreviewCaseNumber => '[номер обращения заявителя]';

  @override
  String get moderationBackToQueue => 'Вернуться к очереди';

  @override
  String get queueCaseSearchHint => 'Номер обращения, например KZ-2026-000002';

  @override
  String get queueCaseSearchSubmit => 'Открыть обращение';

  @override
  String get queueCaseNotFound => 'Обращения с таким номером нет.';

  @override
  String get caseAppealFactAction => 'Обжалуемая мера';

  @override
  String get caseAppealFactRule => 'Правило';

  @override
  String get caseAppealFactReason => 'Причина';

  @override
  String get caseAppealFactActionDate => 'Применена';

  @override
  String get caseAppealActionError => 'Не удалось загрузить обжалуемое решение';

  @override
  String get caseAppealActionLoading => 'Загрузка обжалуемого решения';

  @override
  String userActionNotApplied(String reason) {
    return 'Обращение зарегистрировано, но мера не применена. $reason';
  }

  @override
  String caseReplyTextNumberHelper(String placeholder) {
    return 'Вместо $placeholder каждый заявитель получит номер своего обращения.';
  }

  @override
  String get caseEventReasonPostReviewFlagged =>
      'Опубликована автоматически, нужен просмотр';

  @override
  String get caseEventReasonStopWordMatch => 'Совпадение со стоп-словом';

  @override
  String get caseDeadlineClosed => 'Срок';

  @override
  String inviteFileDocumentTitle(String id) {
    return 'Файл приглашений $id';
  }
}
