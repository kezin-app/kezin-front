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
  String get eventPageDetailsTitle => 'Детали';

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
}
