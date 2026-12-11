// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_plans_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientPlansLocalizationsRu extends ClientPlansLocalizations {
  ClientPlansLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get planDraftUntitled => 'Встреча без названия';

  @override
  String get planNoDate => 'Дата не указана';

  @override
  String planDateTime(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString · $timeString';
  }

  @override
  String planDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.d(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String planMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String planWeekday(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.E(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get planStatusGoing => 'Вы идёте';

  @override
  String get planStatusPending => 'Заявка отправлена';

  @override
  String get planStatusWaitlisted => 'В листе ожидания';

  @override
  String planStatusWaitlistedPosition(int position) {
    return 'Лист ожидания: место $position';
  }

  @override
  String get planStatusOrganizing => 'Вы организатор';

  @override
  String get planStatusDraft => 'Черновик';

  @override
  String get planStatusUnderReview => 'На проверке';

  @override
  String get planStatusCancelled => 'Отменена';

  @override
  String planStatusCancelledWithReason(String reason) {
    return 'Отменена: $reason';
  }

  @override
  String get planActionConfirm => 'Я приду';

  @override
  String get planActionShowQr => 'Показать QR';

  @override
  String get planActionScanQr => 'Сканировать QR';

  @override
  String get planUpcomingEmptyTitle => 'Предстоящих встреч нет';

  @override
  String get planUpcomingEmptyDescription =>
      'Здесь появятся встречи, на которые вы идёте или которые организуете.';

  @override
  String get planFindEvent => 'Найти встречу';

  @override
  String get planCreateEvent => 'Создать встречу';

  @override
  String get planLoadErrorTitle => 'Не удалось загрузить встречи';

  @override
  String get planLoadErrorDescription => 'Попробуйте ещё раз чуть позже.';

  @override
  String get planOfflineDescription =>
      'Проверьте соединение и попробуйте снова.';

  @override
  String get planOfflineBanner =>
      'Нет соединения. Показан список с прошлого раза.';

  @override
  String get planRetry => 'Повторить';

  @override
  String get planTabUpcoming => 'Предстоящие';

  @override
  String get planTabPast => 'Прошедшие';

  @override
  String get planTabsLabel => 'Списки моих встреч';

  @override
  String get planStatusAttended => 'Вы были';

  @override
  String get planStatusMissed => 'Пропущено';

  @override
  String get planStatusUnrecorded => 'Явка ещё не отмечена';

  @override
  String get planStatusAuthor => 'Вы автор встречи';

  @override
  String get planStatusAuthorRecorded => 'Вы автор встречи · Явка отмечена';

  @override
  String get planStatusAuthorNotRecorded =>
      'Вы автор встречи · Явка не отмечена';

  @override
  String get planActionCheckOff => 'Отметить, кто был';

  @override
  String get planPastEmptyTitle => 'Прошедших встреч пока нет';

  @override
  String get planPastEmptyDescription =>
      'Здесь останутся встречи, на которых вы были или которые организовали.';

  @override
  String get planTabSaved => 'Сохранённые';

  @override
  String get planSavedEnded => 'Завершена';

  @override
  String get planSavedHidden => 'Недоступна';

  @override
  String get planSavedFull => 'Мест нет';

  @override
  String planSavedSeatsLeft(int count) {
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
  String get planSavedRemoved => 'Удалено из сохранённых';

  @override
  String get planSavedUndo => 'Отменить';

  @override
  String get planSavedUpdateFailed =>
      'Не удалось обновить сохранённые. Попробуйте ещё раз.';

  @override
  String get planSavedEmptyTitle => 'Пока ничего не сохранено';

  @override
  String get planSavedEmptyDescription =>
      'Нажмите на закладку на карточке встречи, чтобы сохранить её на потом.';

  @override
  String get planChatEntry => 'Чат';

  @override
  String planChatEntryUnread(String count) {
    return 'Чат · $count';
  }

  @override
  String get myEventsWallTitle => 'Здесь будут ваши встречи';

  @override
  String get myEventsWallDescription =>
      'Зарегистрируйтесь — и встречи, на которые вы записались, появятся здесь вместе с их чатами.';

  @override
  String get myEventsWallBenefitSignUps => 'Ваши записи и ваши встречи';

  @override
  String get myEventsWallBenefitChats => 'Чаты встреч';

  @override
  String get myEventsWallBenefitReminders =>
      'Напоминания и подтверждение участия';
}
