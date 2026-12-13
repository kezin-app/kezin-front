// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_analytics_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminAnalyticsLocalizationsKk extends AdminAnalyticsLocalizations {
  AdminAnalyticsLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get analyticsTabsLabel => 'Метрика бөлімдері';

  @override
  String get analyticsTabMetrics => 'Метрикалар';

  @override
  String get analyticsTabFunnel => 'Воронка';

  @override
  String get analyticsTabUserCounts => 'Қазақстандағы пайдаланушылар';

  @override
  String get analyticsRefresh => 'Жаңарту';

  @override
  String get analyticsRetry => 'Қайталау';

  @override
  String get analyticsPeriodLabel => 'Кезең';

  @override
  String get analyticsPeriodApply => 'Қолдану';

  @override
  String get analyticsPeriodCancel => 'Болдырмау';

  @override
  String get analyticsFilterAll => 'Барлығы';

  @override
  String get analyticsFilterCategory => 'Санат';

  @override
  String get analyticsFilterPlatform => 'Платформа';

  @override
  String get analyticsFilterEventType => 'Іс-шара түрі';

  @override
  String get analyticsEventTypePublic => 'Ашық';

  @override
  String get analyticsEventTypePrivate => 'Жабық';

  @override
  String get analyticsPlatformIos => 'iOS';

  @override
  String get analyticsPlatformAndroid => 'Android';

  @override
  String get analyticsPlatformWeb => 'Веб';

  @override
  String get analyticsNone => '—';

  @override
  String get analyticsNotAvailable => 'жоқ';

  @override
  String analyticsPercent(int value) {
    return '$value %';
  }

  @override
  String analyticsPagination(int page, int total) {
    return '$page-бет, барлығы $total';
  }

  @override
  String get analyticsColumnDay => 'Күн';

  @override
  String get analyticsEmptyDescription =>
      'Басқа кезеңді немесе басқа сүзгілерді таңдаңыз.';

  @override
  String get analyticsErrorTitle => 'Көрсеткіштер жүктелмеді';

  @override
  String get analyticsErrorDescription => 'Сәлден кейін қайталап көріңіз.';

  @override
  String get analyticsErrorRange =>
      'Кезең дұрыс емес. Басталу күнін аяқталу күнінен кеш емес етіп таңдаңыз, арасы 400 күннен аспасын.';

  @override
  String get analyticsOfflineTitle => 'Байланыс жоқ';

  @override
  String get analyticsOfflineDescription =>
      'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get analyticsExported => 'CSV файлы жүктелуде.';

  @override
  String get analyticsExportFailed =>
      'Файлды шығару мүмкін болмады. Сәлден кейін қайталап көріңіз.';

  @override
  String get analyticsExportForbidden =>
      'Шығару сіздің рөліңізге қолжетімді емес.';

  @override
  String get metricsTitle => 'Метрикалар';

  @override
  String get metricsDescription =>
      'Кезеңдегі іс-шаралардың қатысу көрсеткіштері. Бұл жиынтық деректер: аты-жөні, телефон нөмірлері және профиль сілтемелері жоқ.';

  @override
  String metricsLastRecalculated(String time) {
    return 'Қайта есептелді: $time';
  }

  @override
  String get metricsEmptyDescription =>
      'Басқа кезеңді немесе басқа сүзгілерді таңдаңыз.';

  @override
  String get metricsFilterType => 'Іс-шара түрі';

  @override
  String get metricsFilterRecording => 'Белгілеу күйі';

  @override
  String get metricsRecordingPending => 'Әлі белгіленбеген';

  @override
  String get metricsRecordingRecorded => 'Белгіленген';

  @override
  String get metricsRecordingNotRecorded => 'Белгіленбеген';

  @override
  String get metricsExportCsv => 'CSV шығару';

  @override
  String get metricsExportWeeklySemantics =>
      'Weekly Attended Participations көрсеткішін CSV ретінде шығару';

  @override
  String get metricsExportEventsSemantics =>
      'Әр іс-шара көрсеткіштерін CSV ретінде шығару';

  @override
  String get metricsWeeklyTitle => 'Weekly Attended Participations';

  @override
  String get metricsWeeklyDescription =>
      'Әр аптадағы іс-шаралардың қатысушы жазбалары (дүйсенбіден жексенбіге дейін, Алматы уақыты) және белгіленген әр іс-шара ұйымдастырушысының автоматты жазбасы.';

  @override
  String get metricsWeeklyTableLabel =>
      'Апта бойынша Weekly Attended Participations';

  @override
  String get metricsWeeklyEmptyTitle => 'Бұл кезеңде апталар жоқ';

  @override
  String get metricsColumnWeek => 'Апта басталуы';

  @override
  String get metricsColumnAttended => 'Қатысулар саны';

  @override
  String get metricsAttendanceTitle => 'Іс-шара бойынша Attendance Rate';

  @override
  String get metricsAttendanceDescription =>
      'Қатысушы жазбаларының келу растауларына қатынасы. Ұйымдастырушының автоматты жазбасы есепке алынбайды; растау болмаса көрсеткіш — жоқ.';

  @override
  String get metricsAttendanceTableLabel => 'Іс-шара бойынша Attendance Rate';

  @override
  String get metricsFillTitle => 'Іс-шара бойынша Fill Rate';

  @override
  String get metricsFillDescription =>
      'Басталу кезіндегі қатысушылардың сыйымдылыққа қатынасы; сыйымдылыққа ұйымдастырушы кіреді.';

  @override
  String get metricsFillTableLabel => 'Іс-шара бойынша Fill Rate';

  @override
  String get metricsEventsEmptyTitle => 'Бұл кезеңде іс-шаралар жоқ';

  @override
  String get metricsColumnEvent => 'Іс-шара ID, түрі, санаты';

  @override
  String metricsEventDetails(String type, String category) {
    return '$type · $category';
  }

  @override
  String get metricsColumnStart => 'Басталу күні';

  @override
  String get metricsColumnRecording => 'Белгілеу күйі';

  @override
  String get metricsColumnRecords => 'Қатысушы жазбалары';

  @override
  String get metricsColumnConfirmations => 'Растаулар';

  @override
  String get metricsColumnAttendanceRate => 'Attendance Rate';

  @override
  String get metricsColumnAtStart => 'Басталуындағы қатысушылар';

  @override
  String get metricsColumnCapacity => 'Сыйымдылық';

  @override
  String get metricsColumnFillRate => 'Fill Rate';

  @override
  String get funnelTitle => 'Воронка';

  @override
  String get funnelDescription =>
      'Кезең бойынша қосылған тәуліктік есептегіштер: іс-шара көру, қосылу, растау және қатысу.';

  @override
  String get funnelNoteTitle => 'Есептегіштер, адамдар емес';

  @override
  String get funnelNote =>
      'Әр көрсеткіш әрекеттерді санайды, адамдарды емес: бір адам бірнеше рет есептелуі мүмкін. «Қатысу» тек қатысушылардың қатысу жазбаларын санайды; ұйымдастырушының автоматты жазбасы есепке алынбайды.';

  @override
  String get funnelTotalsTitle => 'Кезең бойынша жиыны';

  @override
  String get funnelStepView => 'Іс-шара көру';

  @override
  String get funnelStepJoin => 'Қосылу';

  @override
  String get funnelStepConfirm => 'Растау';

  @override
  String get funnelStepAttend => 'Қатысу';

  @override
  String get funnelDaysTitle => 'Күн бойынша';

  @override
  String get funnelDaysDescription =>
      'Кезеңнің әр күніне арналған төрт есептегіш.';

  @override
  String get funnelTableLabel => 'Күн бойынша воронка';

  @override
  String get funnelEmptyTitle => 'Бұл кезеңде есептегіштер жоқ';

  @override
  String get countersTitle => 'Тәуліктік есептегіштер';

  @override
  String get countersDescription =>
      'Воронканы құрайтын анонимді есептегіштер. Жолда аты-жөні, телефон нөмірі, пайдаланушы ID және құрылғы ID жоқ.';

  @override
  String get countersTableLabel => 'Тәуліктік есептегіштер';

  @override
  String get countersEmptyTitle => 'Бұл кезеңде есептегіштер жоқ';

  @override
  String get countersFilterName => 'Есептегіш';

  @override
  String get countersColumnName => 'Оқиға атауы';

  @override
  String get countersColumnPlatform => 'Платформа';

  @override
  String get countersColumnAppVersion => 'Қолданба нұсқасы';

  @override
  String get countersColumnScreen => 'Экран';

  @override
  String get countersColumnCategory => 'Санат';

  @override
  String get countersColumnEventType => 'Іс-шара түрі';

  @override
  String get countersColumnCount => 'Саны';

  @override
  String get counterScreenView => 'Экранды көру';

  @override
  String get counterEventView => 'Іс-шараны көру';

  @override
  String get counterJoin => 'Қосылу';

  @override
  String get counterConfirm => 'Растау';

  @override
  String get counterAttend => 'Қатысу';

  @override
  String get counterCreate => 'Іс-шара жасалды';

  @override
  String get counterPublish => 'Іс-шара жарияланды';

  @override
  String get counterReport => 'Шағым жіберілді';

  @override
  String get counterShareOpened => 'Бөлісу сілтемесі ашылды';

  @override
  String get userCountsTitle => 'Қазақстандағы пайдаланушылар';

  @override
  String get userCountsDescription =>
      'Күн ішінде белсенді болған, телефон нөмірі +7 7 деп басталатын немесе қолданба аймағы Қазақстан болатын бірегей кірген пайдаланушылар; тәулігіне бір рет Алматы уақытымен 00:15-те есептеледі.';

  @override
  String get userCountsWarningTitle => 'Заңды өкіл міндетіне жақын';

  @override
  String userCountsWarningMessage(String threshold) {
    return 'Күніне орташа пайдаланушы саны $threshold мәнінен жоғары. Заңды өкіл міндетіне дайындалыңыз.';
  }

  @override
  String get userCountsSummaryTitle => 'Қорытынды';

  @override
  String userCountsAverageDaily(String month) {
    return 'Күніне орташа пайдаланушы саны, $month';
  }

  @override
  String userCountsAverageMonthly(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Айына орташа пайдаланушы саны, соңғы $months ай',
      zero: 'Айына орташа пайдаланушы саны',
    );
    return '$_temp0';
  }

  @override
  String userCountsLatest(String day) {
    return 'Соңғы күндік көрсеткіш, $day';
  }

  @override
  String get userCountsLatestNone => 'Соңғы күндік көрсеткіш';

  @override
  String get userCountsGuests =>
      'Өткен айдағы қонақтар, күніне (құрылғы бойынша бағалау)';

  @override
  String userCountsMethod(String version) {
    return 'Әдіс нұсқасы: $version';
  }

  @override
  String get userCountsDailyTitle => 'Күн бойынша көрсеткіштер';

  @override
  String get userCountsDailyDescription =>
      '00:15 тапсырмасынан күніне бір көрсеткіш. CSV файлында тек күндер мен сандар бар.';

  @override
  String get userCountsTableLabel =>
      'Қазақстандағы пайдаланушылардың күн бойынша көрсеткіштері';

  @override
  String get userCountsEmptyTitle => 'Бұл кезеңде көрсеткіштер жоқ';

  @override
  String get userCountsColumnCount => 'Пайдаланушылар';

  @override
  String get userCountsExportSemantics =>
      'Қазақстандағы пайдаланушылардың күн бойынша көрсеткіштерін CSV ретінде шығару';
}
