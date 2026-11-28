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
  String get queueFiltersClose => 'Закрыть фильтры';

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
  String get queueColumnKind => 'Тип';

  @override
  String get queueColumnTarget => 'Объект';

  @override
  String get queueColumnCategory => 'Категория';

  @override
  String get queueColumnSeverity => 'Серьёзность';

  @override
  String get queueColumnStatus => 'Статус';

  @override
  String get queueColumnReports => 'Жалоб';

  @override
  String get queueColumnAssignee => 'Исполнитель';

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
}
