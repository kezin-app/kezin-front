// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminEventsLocalizationsRu extends AdminEventsLocalizations {
  AdminEventsLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get eventsTitle => 'Встречи';

  @override
  String get eventsDescription =>
      'Найдите любую публичную или приватную встречу.';

  @override
  String get eventsTableLabel => 'Встречи';

  @override
  String get eventsSearchLabel => 'Поиск встреч по идентификатору или названию';

  @override
  String get eventsSearchPlaceholder => 'Идентификатор или название';

  @override
  String get eventsRefresh => 'Обновить';

  @override
  String get eventsRetry => 'Повторить';

  @override
  String get eventsFilters => 'Фильтры';

  @override
  String eventsFiltersWithCount(int count) {
    return 'Фильтры ($count)';
  }

  @override
  String get eventsFiltersSubtitle => 'Сузить список';

  @override
  String get eventsFiltersReset => 'Сбросить';

  @override
  String get eventsFiltersApply => 'Применить';

  @override
  String get eventsFilterCancel => 'Отмена';

  @override
  String get eventsFilterAll => 'Все';

  @override
  String get eventsFilterState => 'Состояние';

  @override
  String get eventsFilterKind => 'Тип';

  @override
  String get eventsFilterPostReviewFlagged => 'Отмечены после публикации';

  @override
  String get eventsFilterOrganizer => 'Идентификатор организатора';

  @override
  String get eventsFilterOrganizerHelper =>
      'Идентификатор пользователя из профиля.';

  @override
  String get eventsFilterStartRange => 'Начало между';

  @override
  String get eventsColumnTitle => 'Название';

  @override
  String get eventsColumnOrganizer => 'Организатор';

  @override
  String get eventsColumnStart => 'Начало';

  @override
  String get eventsColumnCreated => 'Создана';

  @override
  String get eventsColumnReviewDue => 'Срок проверки';

  @override
  String get eventsColumnState => 'Состояние';

  @override
  String get eventsColumnFlags => 'Отметки проверки';

  @override
  String get eventsFlagAlwaysReview => 'Всегда с проверкой';

  @override
  String get eventsFlagPostReview => 'Отмечена после публикации';

  @override
  String get eventsEmptyValue => '-';

  @override
  String get eventsDeletedUser => 'Удалённый пользователь';

  @override
  String get eventsEmptyTitle => 'Нет встреч';

  @override
  String get eventsEmptyDescription => 'Встреч пока нет.';

  @override
  String get eventsEmptyFilteredDescription =>
      'Нет встреч, подходящих под поиск и фильтры.';

  @override
  String get eventsErrorTitle => 'Встречи не загрузились';

  @override
  String get eventsErrorDescription => 'Попробуйте ещё раз чуть позже.';

  @override
  String get eventsOfflineTitle => 'Нет соединения';

  @override
  String get eventsOfflineDescription => 'Проверьте соединение и повторите.';

  @override
  String get eventsError => 'Не удалось загрузить встречи.';

  @override
  String get eventsErrorInvalid => 'Поиск или фильтры заданы неверно.';

  @override
  String get eventsErrorForbidden => 'Недоступно для вашей роли.';

  @override
  String eventsPagination(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get eventKindPublic => 'Публичная';

  @override
  String get eventKindPrivate => 'Приватная';

  @override
  String get eventStateDraft => 'Черновик';

  @override
  String get eventStateUnderReview => 'На проверке';

  @override
  String get eventStatePublished => 'Опубликована';

  @override
  String get eventStateHidden => 'Скрыта';

  @override
  String get eventStateCancelled => 'Отменена';

  @override
  String get eventStateCompleted => 'Завершена';

  @override
  String get eventReviewReasonPilot => 'Пилотный период';

  @override
  String get eventReviewReasonTwoPerson => 'Встреча для двоих';

  @override
  String get eventReviewReasonGenderRestricted => 'Ограничение по полу';

  @override
  String get eventReviewReasonStopWordAmbiguous => 'Стоп-слово, неоднозначно';

  @override
  String get eventReviewReasonStopWordAutoHidden =>
      'Стоп-слово, скрыта автоматически';

  @override
  String get eventJoinOpen => 'Свободное присоединение';

  @override
  String get eventJoinApproval => 'С подтверждением';

  @override
  String get eventLanguageRu => 'Русский';

  @override
  String get eventLanguageKk => 'Казахский';

  @override
  String get eventLanguageEn => 'Английский';

  @override
  String get eventLanguageOther => 'Другой';

  @override
  String get eventGenderFemale => 'Женщины';

  @override
  String get eventGenderMale => 'Мужчины';

  @override
  String get eventActorOrganizer => 'Организатор';

  @override
  String get eventActorModerator => 'Модератор';

  @override
  String get eventActorSystem => 'Система';

  @override
  String get eventRecordingPending => 'Ещё не отмечено';

  @override
  String get eventRecordingRecorded => 'Отмечено';

  @override
  String get eventRecordingNotRecorded => 'Не отмечено';

  @override
  String get eventYes => 'Да';

  @override
  String get eventNo => 'Нет';

  @override
  String get eventLoading => 'Загрузка встречи';

  @override
  String get eventRefresh => 'Обновить';

  @override
  String get eventBack => 'Назад';

  @override
  String get eventNotFoundTitle => 'Встреча не найдена';

  @override
  String get eventNotFoundDescription =>
      'Возможно, она удалена или идентификатор неверный.';

  @override
  String get eventSectionOverview => 'Встреча';

  @override
  String get eventSectionReview => 'Маршрут проверки';

  @override
  String get eventSectionStatus => 'Возврат, скрытие и отмена';

  @override
  String get eventSectionContent => 'Описание и фото';

  @override
  String get eventSectionHistory => 'История состояний';

  @override
  String get eventSectionChanges => 'Изменения';

  @override
  String eventIdValue(String id) {
    return 'Идентификатор встречи: $id';
  }

  @override
  String get eventFactOrganizer => 'Организатор';

  @override
  String get eventFactCategory => 'Категория';

  @override
  String get eventFactLanguages => 'Языки';

  @override
  String get eventFactWhen => 'Когда';

  @override
  String get eventFactCity => 'Город и район';

  @override
  String get eventFactAddress => 'Адрес';

  @override
  String get eventFactPrivateAddress => 'Адрес (виден только сотрудникам)';

  @override
  String get eventFactMeetingPoint => 'Место встречи';

  @override
  String get eventFactCapacity => 'Мест';

  @override
  String get eventFactJoinPolicy => 'Присоединение';

  @override
  String get eventFactCounts => 'Участники';

  @override
  String eventCountsValue(int going, int confirmed, int waitlist, int pending) {
    return 'Идут: $going, подтверждены: $confirmed, в листе ожидания: $waitlist, ожидают: $pending';
  }

  @override
  String get eventFactRecording => 'Отметка посещения';

  @override
  String get eventFactCreated => 'Создана';

  @override
  String get eventFactFirstPublished => 'Впервые опубликована';

  @override
  String get eventFactRestriction => 'Ограничение по возрасту и полу';

  @override
  String eventRestrictionAgeRange(int min, int max) {
    return 'Возраст: от $min до $max';
  }

  @override
  String eventRestrictionAgeFrom(int min) {
    return 'Возраст: от $min';
  }

  @override
  String eventRestrictionAgeTo(int max) {
    return 'Возраст: до $max';
  }

  @override
  String eventRestrictionGender(String gender) {
    return 'пол: $gender';
  }

  @override
  String eventRestrictionReason(String reason) {
    return 'обоснование: $reason';
  }

  @override
  String eventRangeSameDay(String date, String from, String to) {
    return '$date, $from - $to';
  }

  @override
  String get eventOpenOrganizer => 'Открыть профиль организатора';

  @override
  String get eventReviewReasons => 'Причины проверки';

  @override
  String get eventReviewAlways => 'Всегда с проверкой';

  @override
  String get eventReviewRequested => 'Проверка запрошена';

  @override
  String get eventReviewTarget => 'Целевой срок';

  @override
  String get eventReviewMaximum => 'Предельный срок';

  @override
  String get eventReviewPostFlag => 'Отмечена после публикации';

  @override
  String get eventReviewRound => 'Круг проверки';

  @override
  String get eventOpenReviewCase => 'Открыть обращение на проверку';

  @override
  String get eventReturnReason => 'Причина возврата';

  @override
  String get eventHiddenReason => 'Причина скрытия';

  @override
  String get eventRemovedAt => 'Удалена';

  @override
  String get eventUnpublishedByAccount =>
      'Снята с публикации из-за статуса аккаунта';

  @override
  String get eventCancelledBy => 'Отменил';

  @override
  String get eventCancelledAt => 'Отменена';

  @override
  String get eventCancelReason => 'Причина отмены';

  @override
  String get eventCancelCounted => 'Учтено в репутации';

  @override
  String get eventHistoryEmpty => 'Шагов пока нет.';

  @override
  String eventHistoryFrom(String state) {
    return 'Из состояния: $state';
  }

  @override
  String get eventChangesEmpty => 'После публикации встречу не редактировали.';

  @override
  String get eventChangeEdited => 'Изменено';

  @override
  String get eventChangeWithinTwoHours => 'Менее чем за два часа до начала';

  @override
  String get eventChangeCountedAsCancellation => 'Учтено как отмена';

  @override
  String get eventOpenCase => 'Открыть обращение';

  @override
  String get eventTabsLabel => 'Разделы встречи';

  @override
  String get eventTabDetails => 'Сведения';

  @override
  String get eventTabAttendance => 'Посещаемость';

  @override
  String get attendanceLoading => 'Загрузка посещаемости';

  @override
  String get attendanceErrorTitle => 'Посещаемость не загрузилась';

  @override
  String get attendanceUnavailableTitle => 'Посещаемость недоступна';

  @override
  String get attendanceUnavailableDescription =>
      'У отменённой или неопубликованной встречи нет посещаемости.';

  @override
  String attendanceInsideWindowTitle(String time) {
    return 'Только чтение до $time';
  }

  @override
  String get attendanceInsideWindowMessage =>
      'Организатор исправляет отметки в приложении, пока не пройдёт 24 часа после окончания встречи. После этого их может исправить персонал.';

  @override
  String get attendanceRoleReadOnlyTitle =>
      'Ваша роль только читает посещаемость';

  @override
  String get attendanceRoleReadOnlyMessage =>
      'Отметки исправляют модераторы и администраторы.';

  @override
  String get attendanceFactWindow => 'Окно организатора закрывается';

  @override
  String get attendanceFactRecords => 'Отметок участников';

  @override
  String get attendanceFactConfirmations => 'Подтверждений';

  @override
  String get attendanceTableLabel => 'Посещаемость встречи';

  @override
  String get attendanceColumnPerson => 'Человек';

  @override
  String get attendanceColumnRecord => 'Отметка';

  @override
  String get attendanceColumnMethods => 'Способы';

  @override
  String get attendanceColumnCreatedBy => 'Кто отметил';

  @override
  String get attendanceColumnCorrections => 'Исправления';

  @override
  String get attendanceNoCorrections => 'Исправлений нет';

  @override
  String get attendanceEmptyTitle => 'Участников нет';

  @override
  String get attendanceEmptyDescription =>
      'Никто не присоединился к этой встрече.';

  @override
  String get attendanceRecorded => 'Отмечено';

  @override
  String get attendanceNoRecord => 'Нет отметки';

  @override
  String get attendanceMethodQr => 'QR-код';

  @override
  String get attendanceMethodCheckoff => 'Отметка организатора';

  @override
  String get attendanceMethodModerator => 'Модератор';

  @override
  String get attendanceMethodAuthor => 'Автор';

  @override
  String get attendanceActorParticipant => 'Участник';

  @override
  String attendanceActor(String name, String role) {
    return '$name ($role)';
  }

  @override
  String attendanceOrganizerRow(String name) {
    return '$name (организатор)';
  }

  @override
  String get attendanceAuthorLocked => 'Автоматическая отметка, только чтение';

  @override
  String get attendanceCorrectionAdded => 'Добавлена';

  @override
  String get attendanceCorrectionRemoved => 'Удалена';

  @override
  String get attendanceCorrectionFromCase => 'По спорному обращению';

  @override
  String get attendanceColumnActions => 'Действия';

  @override
  String get attendanceAdd => 'Добавить отметку';

  @override
  String get attendanceRemove => 'Удалить отметку';

  @override
  String attendanceAddSemantics(String name) {
    return 'Добавить отметку о посещении для $name';
  }

  @override
  String attendanceRemoveSemantics(String name) {
    return 'Удалить отметку о посещении у $name';
  }

  @override
  String get attendanceCancel => 'Отмена';

  @override
  String attendanceAddTitle(String name) {
    return 'Добавить отметку для $name';
  }

  @override
  String attendanceRemoveTitle(String name) {
    return 'Удалить отметку у $name';
  }

  @override
  String get attendanceAddDescription =>
      'Отметка добавится со способом «модератор». Надёжность, процент посещаемости и метрики пересчитает сервер. Исправление попадёт в журнал, его нельзя изменить или удалить.';

  @override
  String get attendanceRemoveDescription =>
      'Отметка будет удалена. Надёжность, процент посещаемости и метрики пересчитает сервер. Исправление попадёт в журнал, его нельзя изменить или удалить.';

  @override
  String get attendanceReasonLabel => 'Причина';

  @override
  String get attendanceReasonHelper =>
      'Напишите, почему меняется отметка, от 5 до 500 символов.';

  @override
  String get attendanceCorrectionReasonError =>
      'Напишите причину от 5 до 500 символов.';

  @override
  String get attendanceLinkedToCase =>
      'Исправление будет привязано к спорному обращению.';

  @override
  String get attendanceCorrectionErrorTitle => 'Отметка не изменена';

  @override
  String get attendanceCorrectionError =>
      'Не удалось сохранить исправление. Попробуйте ещё раз чуть позже.';

  @override
  String get attendanceErrorNotParticipant =>
      'Этот человек не был участником встречи, поэтому отметку ему поставить нельзя.';

  @override
  String get attendanceErrorAuthorLocked =>
      'Автоматическую отметку организатора изменить нельзя.';

  @override
  String get attendanceErrorAlreadyExists =>
      'У этого человека уже есть отметка. Вкладка обновлена.';

  @override
  String get attendanceErrorRecordNotFound =>
      'У этого человека нет отметки для удаления. Вкладка обновлена.';

  @override
  String get attendanceErrorWindowOpen =>
      'Организатор ещё может исправлять отметки в приложении. Вкладка обновлена.';

  @override
  String get attendanceErrorCaseLinkInvalid =>
      'Спорное обращение не относится к этой встрече.';

  @override
  String get attendanceAddedSnackbar => 'Отметка добавлена.';

  @override
  String get attendanceRemovedSnackbar => 'Отметка удалена.';

  @override
  String get attendanceFromCaseTitle => 'Открыто из спорного обращения';

  @override
  String get attendanceFromCaseMessage =>
      'Исправления привязываются к обращению. Вернитесь к нему, чтобы ответить автору жалобы в срок.';

  @override
  String get attendanceReturnToCase => 'Вернуться к обращению';

  @override
  String get eventCancelCodeWeatherOrForceMajeure => 'Погода или форс-мажор';

  @override
  String get eventCancelCodeNotEnoughParticipants => 'Недостаточно участников';

  @override
  String get eventCancelCodeOrganizerCannotAttend =>
      'Организатор не может прийти';

  @override
  String get eventCancelCodeVenueUnavailable => 'Площадка недоступна';

  @override
  String get eventCancelCodeOther => 'Другое';

  @override
  String get eventCancelCodeAccountDeleted => 'Аккаунт удалён';

  @override
  String get eventCancelCodeModeratorDecision => 'Решение модератора';

  @override
  String get eventCancelReasonText => 'Комментарий к отмене';

  @override
  String eventDocumentTitle(String id) {
    return 'Встреча $id';
  }
}
