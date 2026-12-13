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
  String get analyticsTabFunnel => 'Воронка';

  @override
  String get analyticsTabUserCounts => 'Пользователи из Казахстана';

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
  String get analyticsFilterPlatform => 'Платформа';

  @override
  String get analyticsFilterEventType => 'Тип встречи';

  @override
  String get analyticsEventTypePublic => 'Публичная';

  @override
  String get analyticsEventTypePrivate => 'Приватная';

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
  String get analyticsColumnDay => 'День';

  @override
  String get analyticsEmptyDescription =>
      'Выберите другой период или другие фильтры.';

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
      'Показатели посещаемости встреч за период. Это агрегаты: без имён, номеров телефонов и ссылок на профили.';

  @override
  String metricsLastRecalculated(String time) {
    return 'Пересчитано $time';
  }

  @override
  String get metricsEmptyDescription =>
      'Выберите другой период или другие фильтры.';

  @override
  String get metricsFilterType => 'Тип встречи';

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
      'Выгрузить показатели каждой встречи в CSV';

  @override
  String get metricsWeeklyTitle => 'Weekly Attended Participations';

  @override
  String get metricsWeeklyDescription =>
      'Записи участников встреч каждой недели (с понедельника по воскресенье, время Алматы) плюс автоматическая запись организатора каждой отмеченной встречи.';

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
  String get metricsAttendanceTitle => 'Attendance Rate по встречам';

  @override
  String get metricsAttendanceDescription =>
      'Записи участников, делённые на подтверждения посещения. Автоматическая запись организатора не учитывается; без подтверждений показатель — н/д.';

  @override
  String get metricsAttendanceTableLabel => 'Attendance Rate по встречам';

  @override
  String get metricsFillTitle => 'Fill Rate по встречам';

  @override
  String get metricsFillDescription =>
      'Участники на старте, делённые на вместимость, в которую входит организатор.';

  @override
  String get metricsFillTableLabel => 'Fill Rate по встречам';

  @override
  String get metricsEventsEmptyTitle => 'В этом периоде нет встреч';

  @override
  String get metricsColumnEvent => 'ID встречи, тип, категория';

  @override
  String metricsEventDetails(String type, String category) {
    return '$type · $category';
  }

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

  @override
  String get funnelTitle => 'Воронка';

  @override
  String get funnelDescription =>
      'Суточные счётчики, сложенные за период: просмотры встреч, присоединения, подтверждения и посещения.';

  @override
  String get funnelNoteTitle => 'Счётчики, а не люди';

  @override
  String get funnelNote =>
      'Каждый показатель считает действия, а не людей: один человек может быть учтён несколько раз. «Посещения» считают только записи посещения участников; автоматическая запись организатора не учитывается.';

  @override
  String get funnelTotalsTitle => 'Итого за период';

  @override
  String get funnelStepView => 'Просмотры встреч';

  @override
  String get funnelStepJoin => 'Присоединения';

  @override
  String get funnelStepConfirm => 'Подтверждения';

  @override
  String get funnelStepAttend => 'Посещения';

  @override
  String get funnelDaysTitle => 'По дням';

  @override
  String get funnelDaysDescription => 'Четыре счётчика за каждый день периода.';

  @override
  String get funnelTableLabel => 'Воронка по дням';

  @override
  String get funnelEmptyTitle => 'В этом периоде нет счётчиков';

  @override
  String get countersTitle => 'Суточные счётчики';

  @override
  String get countersDescription =>
      'Анонимные счётчики, из которых сложена воронка. В строке нет имени, номера телефона, ID пользователя и ID устройства.';

  @override
  String get countersTableLabel => 'Суточные счётчики';

  @override
  String get countersEmptyTitle => 'В этом периоде нет счётчиков';

  @override
  String get countersFilterName => 'Счётчик';

  @override
  String get countersColumnName => 'Счётчик';

  @override
  String get countersColumnPlatform => 'Платформа';

  @override
  String get countersColumnAppVersion => 'Версия приложения';

  @override
  String get countersColumnScreen => 'Экран';

  @override
  String get countersColumnCategory => 'Категория';

  @override
  String get countersColumnEventType => 'Тип встречи';

  @override
  String get countersColumnCount => 'Количество';

  @override
  String get counterScreenView => 'Просмотр экрана';

  @override
  String get counterEventView => 'Просмотр встречи';

  @override
  String get counterJoin => 'Присоединение';

  @override
  String get counterConfirm => 'Подтверждение';

  @override
  String get counterAttend => 'Посещение';

  @override
  String get counterCreate => 'Встреча создана';

  @override
  String get counterPublish => 'Встреча опубликована';

  @override
  String get counterReport => 'Жалоба отправлена';

  @override
  String get counterShareOpened => 'Открыта ссылка встречи';

  @override
  String get userCountsTitle => 'Пользователи из Казахстана';

  @override
  String get userCountsDescription =>
      'Уникальные авторизованные пользователи, активные в течение дня, чей номер телефона начинается с +7 7 или регион приложения — Казахстан; подсчёт раз в сутки в 00:15 по Алматы.';

  @override
  String get userCountsWarningTitle =>
      'Близко к обязанности иметь законного представителя';

  @override
  String userCountsWarningMessage(String threshold) {
    return 'Среднее число пользователей в день выше $threshold. Подготовьтесь к обязанности иметь законного представителя.';
  }

  @override
  String get userCountsSummaryTitle => 'Сводка';

  @override
  String userCountsAverageDaily(String month) {
    return 'Среднее число пользователей в день, $month';
  }

  @override
  String userCountsAverageMonthly(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Среднее число пользователей в месяц, последние $months месяца',
      many: 'Среднее число пользователей в месяц, последние $months месяцев',
      few: 'Среднее число пользователей в месяц, последние $months месяца',
      one: 'Среднее число пользователей в месяц, последний $months месяц',
      zero: 'Среднее число пользователей в месяц',
    );
    return '$_temp0';
  }

  @override
  String userCountsLatest(String day) {
    return 'Последний дневной показатель, $day';
  }

  @override
  String get userCountsLatestNone => 'Последний дневной показатель';

  @override
  String get userCountsGuests =>
      'Гости в день за прошлый месяц (оценка по устройствам)';

  @override
  String userCountsMethod(String version) {
    return 'Версия метода: $version';
  }

  @override
  String get userCountsDailyTitle => 'Показатели по дням';

  @override
  String get userCountsDailyDescription =>
      'Один показатель в день из задачи в 00:15. В CSV только даты и числа.';

  @override
  String get userCountsTableLabel =>
      'Показатели пользователей из Казахстана по дням';

  @override
  String get userCountsEmptyTitle => 'В этом периоде нет показателей';

  @override
  String get userCountsColumnCount => 'Пользователи';

  @override
  String get userCountsExportSemantics =>
      'Выгрузить показатели пользователей из Казахстана по дням в CSV';
}
