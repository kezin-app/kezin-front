// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_analytics_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminAnalyticsLocalizationsRu extends AdminAnalyticsLocalizations {
  AdminAnalyticsLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get analyticsTabsLabel => 'Разделы метрик';

  @override
  String get analyticsTabMetrics => 'Метрики';

  @override
  String get analyticsRefresh => 'Обновить';

  @override
  String get analyticsRetry => 'Повторить';

  @override
  String get analyticsPeriodLabel => 'Период';

  @override
  String get analyticsPeriodApply => 'Применить';

  @override
  String get analyticsPeriodCancel => 'Отмена';

  @override
  String get analyticsFilterAll => 'Все';

  @override
  String get analyticsFilterCategory => 'Категория';

  @override
  String get analyticsEventTypePublic => 'Публичное';

  @override
  String get analyticsEventTypePrivate => 'Приватное';

  @override
  String get analyticsPlatformIos => 'iOS';

  @override
  String get analyticsPlatformAndroid => 'Android';

  @override
  String get analyticsPlatformWeb => 'Веб';

  @override
  String get analyticsNone => '—';

  @override
  String get analyticsNotAvailable => 'н/д';

  @override
  String analyticsPercent(int value) {
    return '$value %';
  }

  @override
  String analyticsPagination(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String get analyticsErrorTitle => 'Не удалось загрузить показатели';

  @override
  String get analyticsErrorDescription => 'Повторите попытку чуть позже.';

  @override
  String get analyticsErrorRange =>
      'Период указан неверно. Выберите дату начала не позже даты окончания, между ними не более 400 дней.';

  @override
  String get analyticsOfflineTitle => 'Нет соединения';

  @override
  String get analyticsOfflineDescription =>
      'Проверьте соединение и повторите попытку.';

  @override
  String get analyticsExported => 'Файл CSV скачивается.';

  @override
  String get analyticsExportFailed =>
      'Не удалось выгрузить файл. Повторите попытку чуть позже.';

  @override
  String get analyticsExportForbidden => 'Выгрузка недоступна для вашей роли.';

  @override
  String get metricsTitle => 'Метрики';

  @override
  String get metricsDescription =>
      'Показатели посещаемости событий за период. Это агрегаты: без имён, номеров телефонов и ссылок на профили.';

  @override
  String metricsLastRecalculated(String time) {
    return 'Пересчитано $time';
  }

  @override
  String get metricsEmptyDescription =>
      'Выберите другой период или другие фильтры.';

  @override
  String get metricsFilterType => 'Тип события';

  @override
  String get metricsFilterRecording => 'Статус отметки';

  @override
  String get metricsRecordingPending => 'Ещё не отмечено';

  @override
  String get metricsRecordingRecorded => 'Отмечено';

  @override
  String get metricsRecordingNotRecorded => 'Не отмечено';

  @override
  String get metricsExportCsv => 'Выгрузить CSV';

  @override
  String get metricsExportWeeklySemantics =>
      'Выгрузить Weekly Attended Participations в CSV';

  @override
  String get metricsExportEventsSemantics =>
      'Выгрузить показатели каждого события в CSV';

  @override
  String get metricsWeeklyTitle => 'Weekly Attended Participations';

  @override
  String get metricsWeeklyDescription =>
      'Записи участников событий каждой недели (с понедельника по воскресенье, время Алматы) плюс автоматическая запись организатора каждого отмеченного события.';

  @override
  String get metricsWeeklyTableLabel =>
      'Weekly Attended Participations по неделям';

  @override
  String get metricsWeeklyEmptyTitle => 'В этом периоде нет недель';

  @override
  String get metricsColumnWeek => 'Неделя с';

  @override
  String get metricsColumnAttended => 'Посещённые участия';

  @override
  String get metricsAttendanceTitle => 'Attendance Rate по событиям';

  @override
  String get metricsAttendanceDescription =>
      'Записи участников, делённые на подтверждения посещения. Автоматическая запись организатора не учитывается; без подтверждений показатель — н/д.';

  @override
  String get metricsAttendanceTableLabel => 'Attendance Rate по событиям';

  @override
  String get metricsFillTitle => 'Fill Rate по событиям';

  @override
  String get metricsFillDescription =>
      'Участники на старте, делённые на вместимость, в которую входит организатор.';

  @override
  String get metricsFillTableLabel => 'Fill Rate по событиям';

  @override
  String get metricsEventsEmptyTitle => 'В этом периоде нет событий';

  @override
  String get metricsColumnEventId => 'ID события';

  @override
  String get metricsColumnType => 'Тип';

  @override
  String get metricsColumnCategory => 'Категория';

  @override
  String get metricsColumnStart => 'Дата начала';

  @override
  String get metricsColumnRecording => 'Статус отметки';

  @override
  String get metricsColumnRecords => 'Записи участников';

  @override
  String get metricsColumnConfirmations => 'Подтверждения';

  @override
  String get metricsColumnAttendanceRate => 'Attendance Rate';

  @override
  String get metricsColumnAtStart => 'Участников на старте';

  @override
  String get metricsColumnCapacity => 'Вместимость';

  @override
  String get metricsColumnFillRate => 'Fill Rate';
}
