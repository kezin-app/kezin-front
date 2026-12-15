// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_moderation_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminModerationLocalizationsKk extends AdminModerationLocalizations {
  AdminModerationLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get queueTitle => 'Модерация кезегі';

  @override
  String get moderationScreensLabel => 'Модерация экрандары';

  @override
  String get moderationLinkQueue => 'Кезек';

  @override
  String get queueTableLabel => 'Модерация кезегі';

  @override
  String get queueRefresh => 'Жаңарту';

  @override
  String get queueFilters => 'Сүзгілер';

  @override
  String queueFiltersWithCount(int count) {
    return 'Сүзгілер ($count)';
  }

  @override
  String get queueFiltersSubtitle => 'Кезекті тарылту';

  @override
  String get queueFiltersReset => 'Тазалау';

  @override
  String get queueFiltersApply => 'Қолдану';

  @override
  String get queueFilterAll => 'Барлығы';

  @override
  String get queueFilterItemKind => 'Элемент';

  @override
  String get queueFilterCaseKind => 'Өтініш түрі';

  @override
  String get queueFilterSeverity => 'Маңыздылығы';

  @override
  String get queueFilterStatus => 'Күйі';

  @override
  String get queueFilterAssignee => 'Орындаушы';

  @override
  String get queueFilterAssigneeAnyone => 'Кез келген';

  @override
  String get queueFilterAssigneeMe => 'Маған тағайындалған';

  @override
  String get queueFilterAssigneeUnassigned => 'Тағайындалмаған';

  @override
  String get queueFilterOverdueOnly => 'Тек мерзімі өткендер';

  @override
  String get queueColumnCase => 'Өтініш';

  @override
  String get queueColumnKindCategory => 'Түрі мен санаты';

  @override
  String get queueColumnTarget => 'Нысан';

  @override
  String queueReportsCount(int count) {
    return '$count шағым';
  }

  @override
  String get queueColumnSeverity => 'Маңыздылығы';

  @override
  String get queueColumnStatus => 'Күйі';

  @override
  String get queueColumnStatusAssignee => 'Күйі мен орындаушысы';

  @override
  String get queueColumnLegalDeadline => 'Заңды мерзім';

  @override
  String get queueColumnTargetDeadline => 'Мақсатты мерзім';

  @override
  String get queueEmptyValue => '-';

  @override
  String get queueNoCaseNumber => 'Нөмірсіз';

  @override
  String get queueUnassigned => 'Тағайындалмаған';

  @override
  String get queueNoCategory => 'Санатсыз';

  @override
  String get queueNoSeverity => 'Берілмеген';

  @override
  String get queueItemCase => 'Өтініш';

  @override
  String get queueItemCaseGroup => 'Өтініштер тобы';

  @override
  String get queueItemInvitationFile => 'Шақырулар файлы';

  @override
  String get queueKindReport => 'Шағым';

  @override
  String get queueKindAppeal => 'Апелляция';

  @override
  String get queueKindGuestComplaint => 'Қонақтың шағымы';

  @override
  String get queueKindEventReview => 'Кездесуді тексеру';

  @override
  String get queueKindStaffReport => 'Қызметкердің өтініші';

  @override
  String get queueTargetEvent => 'Кездесу';

  @override
  String get queueTargetUser => 'Пайдаланушы';

  @override
  String get queueTargetAvatar => 'Аватар';

  @override
  String get queueTargetCoverPhoto => 'Мұқаба';

  @override
  String get queueTargetMessage => 'Хабарлама';

  @override
  String get queueTargetInvitation => 'Шақыру';

  @override
  String get queueTargetPlatform => 'Платформа';

  @override
  String get queueTargetPhoto => 'Фото';

  @override
  String get queueStatusReceived => 'Алынды';

  @override
  String get queueStatusTriaged => 'Қаралды';

  @override
  String get queueStatusDecided => 'Шешілді';

  @override
  String get queueStatusAnswered => 'Жауап берілді';

  @override
  String get queueStatusAppealed => 'Шағымданылды';

  @override
  String get queueStatusClosed => 'Жабылды';

  @override
  String get queueDeadlineOverdue => 'Мерзімі өтті';

  @override
  String get queueDeadlineAlerted => 'Уақыттың 80 % жұмсалды';

  @override
  String queueDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күннен кейін',
      one: '$count күннен кейін',
    );
    return '$_temp0';
  }

  @override
  String queueDueInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сағаттан кейін',
      one: '$count сағаттан кейін',
    );
    return '$_temp0';
  }

  @override
  String queueDueInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуттан кейін',
      one: '$count минуттан кейін',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күнге кешіктірілді',
      one: '$count күнге кешіктірілді',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сағатқа кешіктірілді',
      one: '$count сағатқа кешіктірілді',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минутқа кешіктірілді',
      one: '$count минутқа кешіктірілді',
    );
    return '$_temp0';
  }

  @override
  String get queueEmptyTitle => 'Кезек бос';

  @override
  String get queueEmptyDescription =>
      'Ашық өтініштер жоқ. Жаңа шағымдар осында шығады.';

  @override
  String get queueEmptyFilteredDescription =>
      'Бұл сүзгілерге ештеңе сәйкес келмейді.';

  @override
  String get queueErrorTitle => 'Кезекті жүктеу мүмкін болмады';

  @override
  String get queueErrorDescription =>
      'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get queueOfflineTitle => 'Байланыс жоқ';

  @override
  String get queueOfflineDescription =>
      'Интернет байланысын тексеріп, қайталап көріңіз.';

  @override
  String get queueRetry => 'Қайталау';

  @override
  String queuePagination(int page, int pages) {
    return '$pages беттің $page-беті';
  }

  @override
  String get queueOpenUnavailable => 'Өтінішті ашу әзірге мүмкін емес.';

  @override
  String get queueCategoryR1 => 'R1 · Қауіп немесе қауіпті мінез-құлық';

  @override
  String get queueCategoryR2 => 'R2 · Кәмелетке толмағанына күдік';

  @override
  String get queueCategoryR3 => 'R3 · Жыныстық мазмұн немесе ұсыныс';

  @override
  String get queueCategoryR4 => 'R4 · Алаяқтық, жасырын ақша, фишинг';

  @override
  String get queueCategoryR5 => 'R5 · Заңсыз мазмұн';

  @override
  String get queueCategoryR6 => 'R6 · Қудалау немесе қорлау';

  @override
  String get queueCategoryR7 => 'R7 · Кемсіту';

  @override
  String get queueCategoryR8 => 'R8 · Шектелген жарнама';

  @override
  String get queueCategoryR9 =>
      'R9 · Ұйымдастырушы келмеді немесе кездесу картаға сәйкес емес';

  @override
  String get queueCategoryR10 => 'R10 · Қатысушының жүйелі түрде келмеуі';

  @override
  String get queueCategoryR11 => 'R11 · Спам';

  @override
  String get queueCategoryR12 => 'R12 · Басқа адам болып көрсету';

  @override
  String get queueCategoryR13 => 'R13 · Менің суретім келісімсіз';

  @override
  String get queueCategoryR14 => 'R14 · Саяси жиын';

  @override
  String get queueCategoryR15 => 'R15 · Платформаның әрекеті';

  @override
  String get queueCategoryR16 => 'R16 · Басқа';

  @override
  String get queueCategoryR17 =>
      'R17 · Жыныстық мақсаттағы немесе танысуға арналған кездесу';

  @override
  String get caseBack => 'Кезекке оралу';

  @override
  String caseTitle(String number) {
    return '$number өтініші';
  }

  @override
  String get caseRefresh => 'Жаңарту';

  @override
  String get caseRetry => 'Қайталау';

  @override
  String get caseLoading => 'Өтініш жүктелуде';

  @override
  String get caseErrorTitle => 'Өтініш жүктелмеді';

  @override
  String get caseErrorDescription => 'Бір минуттан кейін қайталаңыз.';

  @override
  String get caseOfflineTitle => 'Байланыс жоқ';

  @override
  String get caseOfflineDescription => 'Байланысты тексеріп, қайталаңыз.';

  @override
  String get caseNotFoundTitle => 'Өтініш табылмады';

  @override
  String get caseNotFoundDescription =>
      'Ол жойылған болуы немесе сілтеме қате болуы мүмкін.';

  @override
  String get caseAssignToMe => 'Өзіме тағайындау';

  @override
  String get caseChangeAssignee => 'Орындаушыны ауыстыру';

  @override
  String caseAssignTo(String name) {
    return '$name тағайындау';
  }

  @override
  String get caseUnassign => 'Орындаушыны алу';

  @override
  String caseAssignedTo(String name) {
    return 'Орындаушы: $name.';
  }

  @override
  String get caseUnassigned => 'Орындаушы алынды.';

  @override
  String get caseAssignErrorClosed =>
      'Өтініш жабылған, орындаушыны өзгерту мүмкін емес.';

  @override
  String get caseAssignErrorInvalid =>
      'Бұл қызметкерге өтініш тағайындауға болмайды.';

  @override
  String get caseAssignErrorForbidden =>
      'Сіздің рөліңіз орындаушы тағайындауға мүмкіндік бермейді.';

  @override
  String get caseAssignError => 'Тағайындау сақталмады. Қайталаңыз.';

  @override
  String get caseSectionOverview => 'Өтініш';

  @override
  String get caseFactKind => 'Түрі';

  @override
  String get caseFactSource => 'Көзі';

  @override
  String get caseFactStatus => 'Мәртебе';

  @override
  String get caseFactSeverity => 'Маңыздылығы';

  @override
  String get caseFactSuggestedSeverity => 'Ұсынылған маңыздылық';

  @override
  String get caseFactCategory => 'Санат';

  @override
  String get caseFactAssignee => 'Орындаушы';

  @override
  String get caseFactReceived => 'Алынды';

  @override
  String get caseFactLegalDeadline => 'Заңды мерзім';

  @override
  String get caseFactTargetDeadline => 'Мақсатты мерзім';

  @override
  String get caseFactTriageDeadline => 'Бағалау мерзімі';

  @override
  String get caseFactReviewDue => 'Тексеру мерзімі';

  @override
  String get caseFactOutcome => 'Нәтиже';

  @override
  String get caseFactBadFaith => 'Адал емес шағым';

  @override
  String get caseFactGroup => 'Өтініштер тобы';

  @override
  String get caseYes => 'Иә';

  @override
  String get caseNo => 'Жоқ';

  @override
  String get caseNone => '-';

  @override
  String get caseSourceApp => 'Қолданба';

  @override
  String get caseSourceWebForm => 'Веб-форма (қонақ)';

  @override
  String get caseSourceStaff => 'Қызметкер тіркеген';

  @override
  String get caseSourceSystem => 'Жүйе';

  @override
  String get caseOutcomeActionTaken => 'Шара қабылданды';

  @override
  String get caseOutcomeNoViolation => 'Бұзушылық табылмады';

  @override
  String caseDeadlineOverdue(String relative) {
    return 'Мерзімі өтті: $relative';
  }

  @override
  String caseDeadlineAlerted(String relative) {
    return 'Уақыттың 80 %-ы пайдаланылды: $relative';
  }

  @override
  String caseDeadlineValue(String relative, String absolute) {
    return '$relative, $absolute';
  }

  @override
  String caseGroupValue(int count) {
    return '$count өтініш бір объект бойынша';
  }

  @override
  String caseInvitationFileValue(int count) {
    return '$count шағым жіберушіге қатысты';
  }

  @override
  String get caseOpenGroup => 'Өтініштер тобын ашу';

  @override
  String get caseOpenInvitationFile => 'Шақыру құжатын ашу';

  @override
  String get caseSectionReport => 'Шағым';

  @override
  String get caseNoDescription => 'Мәтінсіз: бір басумен жіберілген шағым.';

  @override
  String get caseFactReporter => 'Шағым иесі';

  @override
  String get caseReporterGuest => 'Қонақ (аккаунтсыз)';

  @override
  String get caseFactReporterEmail => 'Шағым иесінің e-mail-ы';

  @override
  String get caseFactHappenedOffline => 'Офлайн болды';

  @override
  String get caseFactOfflineDate => 'Офлайн кездесу күні';

  @override
  String get caseFactContactAllowed => 'Байланысуға болады';

  @override
  String get caseFactDepicted => 'Шағым иесі — суреттегі адам';

  @override
  String get caseSectionEvidence => 'Дәлелдер';

  @override
  String get caseNoEvidence => 'Суреттер жоқ.';

  @override
  String get caseEvidenceViewer => 'Шағымға дәлелдер';

  @override
  String get caseSectionTarget => 'Шағым кезіндегі объект';

  @override
  String get caseFactTargetType => 'Түрі';

  @override
  String get caseFactTargetTitle => 'Атауы';

  @override
  String get caseFactTargetOwner => 'Иесі';

  @override
  String get caseFactCaptured => 'Түсірілген уақыты';

  @override
  String get caseTargetRemoved =>
      'Контент жойылған. Бұл шағым кезіндегі көшірме.';

  @override
  String get caseNoSnapshot => 'Объектінің көшірмесі сақталмаған.';

  @override
  String get caseSnapshotNoDetails => 'Көшірмеде басқа деректер жоқ.';

  @override
  String get caseFactDescription => 'Сипаттамасы';

  @override
  String get caseFactStartsAt => 'Басталуы';

  @override
  String get caseFactPlace => 'Орны';

  @override
  String get caseFactAbout => 'Өзі туралы';

  @override
  String get caseFactInvitationText => 'Шақыру мәтіні';

  @override
  String get caseFactSender => 'Жіберуші';

  @override
  String get caseFactEvent => 'Кездесу';

  @override
  String get caseFactMessage => 'Шағымданған хабарлама';

  @override
  String get caseSnapshotHistory => 'Өзгерістер тарихы';

  @override
  String get caseSnapshotMessages => 'Жақын хабарламалар';

  @override
  String get caseSnapshotMessageReported => 'шағым';

  @override
  String caseSnapshotMessageLine(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String get caseSnapshotPhotos => 'Көшірмедегі фотолар';

  @override
  String get caseSnapshotViewer => 'Көшірмедегі фотолар';

  @override
  String get caseOpenProfile => 'Иесінің профилін ашу';

  @override
  String get caseOpenEvent => 'Кездесу карточкасын ашу';

  @override
  String get caseSectionReporterCases => 'Шағым иесінің басқа өтініштері';

  @override
  String get caseSectionOwnerCases => 'Объект иесіне қатысты басқа өтініштер';

  @override
  String get caseHistoryFiled => 'Берілген шағымдар';

  @override
  String get caseHistoryBadFaith => 'Адал емес шағымдар';

  @override
  String get caseHistoryAgainst => 'Оған қатысты шағымдар';

  @override
  String get caseHistoryActions => '12 айдағы шаралар';

  @override
  String get caseListColumnReporter => 'Шағым иесі';

  @override
  String get caseListEmptyTitle => 'Басқа өтініштер жоқ';

  @override
  String get caseListEmptyDescription => 'Бұрын өтініштер болмаған.';

  @override
  String get caseListErrorTitle => 'Тізім жүктелмеді';

  @override
  String get caseListErrorDescription => 'Бір минуттан кейін қайталаңыз.';

  @override
  String get caseListTableLabelReporter => 'Шағым иесінің басқа өтініштері';

  @override
  String get caseListTableLabelOwner => 'Объект иесіне қатысты басқа өтініштер';

  @override
  String get caseSectionActions => 'Қабылданған шаралар';

  @override
  String get caseNoActions => 'Өтініш бойынша шаралар әлі жоқ.';

  @override
  String get caseActionsLabel => 'Өтініш бойынша шаралар';

  @override
  String caseActionLine(String type, String status) {
    return '$type ($status)';
  }

  @override
  String caseActionLineInterim(String type, String status) {
    return '$type, уақытша ($status)';
  }

  @override
  String caseActionDetail(String rule, String reason) {
    return '$rule: $reason';
  }

  @override
  String get caseActionApproveEvent => 'Кездесу мақұлданды';

  @override
  String get caseActionDeclineEvent => 'Кездесу қабылданбады';

  @override
  String get caseActionHideContent => 'Контент жасырылды';

  @override
  String get caseActionRemoveContent => 'Контент жойылды';

  @override
  String get caseActionHideProfilePhoto => 'Профиль фотосы жасырылды';

  @override
  String get caseActionUnpublishEvent => 'Кездесу жарияланымнан алынды';

  @override
  String get caseActionCancelEvent => 'Кездесу бас тартылды';

  @override
  String get caseActionWarn => 'Ескерту';

  @override
  String get caseActionRestrict => 'Шектеу';

  @override
  String get caseActionSuspend => 'Тоқтата тұру';

  @override
  String get caseActionBan => 'Бұғаттау';

  @override
  String get caseActionRestore => 'Қалпына келтірілді';

  @override
  String get caseActionLiftAutomatedDecision => 'Автоматты шешім күшін жойды';

  @override
  String get caseActionStatusScheduled => 'жоспарланған';

  @override
  String get caseActionStatusActive => 'күшінде';

  @override
  String get caseActionStatusEnded => 'аяқталған';

  @override
  String get caseActionStatusReverted => 'қайтарылған';

  @override
  String get caseSectionReply => 'Шағым иесіне жауап';

  @override
  String get caseNoReply => 'Жауап әлі жіберілмеген.';

  @override
  String caseReplySent(String time, String name) {
    return '$time жіберілді, жауап берген: $name';
  }

  @override
  String caseReplyAppealUntil(String time) {
    return '$time дейін шағымдануға болады';
  }

  @override
  String get caseSectionTimeline => 'Өтініш тарихы';

  @override
  String get caseTimelineLabel => 'Өтініш тарихы';

  @override
  String get caseNoTimeline => 'Қадамдар әлі жоқ.';

  @override
  String get caseTimelineSystem => 'Жүйе';

  @override
  String get caseGroupTitle => 'Өтініштер тобы';

  @override
  String get caseGroupTableLabel => 'Топ өтініштері';

  @override
  String get caseGroupNote => 'Бұл топтағы әр шағым иесі жауап алады.';

  @override
  String get caseGroupEmptyTitle => 'Топта өтініштер жоқ';

  @override
  String get caseGroupEmptyDescription => 'Топта өтініштер жоқ.';

  @override
  String caseGroupPagination(int page, int pages) {
    return '$page-бет, барлығы $pages';
  }

  @override
  String get caseSectionTriage => 'Алғашқы бағалау';

  @override
  String get caseTriageIntro =>
      'Өтініштің ауырлығын белгілеңіз. Сервер мақсатты мерзімді қайта есептейді; заңды мерзім өзгермейді.';

  @override
  String caseTriageSuggested(String severity) {
    return 'Ұсынылған ауырлық: $severity';
  }

  @override
  String caseTriageRepetition(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Соңғы 12 айда сол деңгейдегі $count шара.',
      one: 'Соңғы 12 айда сол деңгейдегі $count шара.',
      zero: 'Соңғы 12 айда сол деңгейдегі шара жоқ.',
    );
    return '$_temp0';
  }

  @override
  String get caseTriageRule =>
      '12 айдағы бір деңгейдегі екі шара келесі өтінішті бір деңгейге көтереді.';

  @override
  String severitySpoken(int level) {
    return 'Ауырлық деңгейі $level';
  }

  @override
  String get caseTriageGroupLabel => 'Ауырлық';

  @override
  String get caseTriageS1 => 'Уақытша шара дереу';

  @override
  String get caseTriageS2 => 'Мазмұнды жою немесе 7–30 күнге тоқтату';

  @override
  String get caseTriageS3 => 'Ескерту немесе түзету';

  @override
  String get caseTriageS4 => 'Автоматты шектеу';

  @override
  String get caseTriageNoteLabel => 'Ескертпе (міндетті емес)';

  @override
  String get caseTriageNoteHelper => 'Тек қызметкерлерге көрінеді.';

  @override
  String get caseSeverityNotSet => 'Алғашқы бағалауда белгіленбеген';

  @override
  String get caseActionNoticeTriageTitle => 'Алдымен ауырлықты белгілеңіз';

  @override
  String get caseActionNoticeTriage =>
      'Біржола бұғаттау үшін ауырлық алғашқы бағалауда белгіленуі керек. Санат бойынша мән тек ұсыныс болып саналады. Терезені жауып, өтініштің алғашқы бағалау бөлімінде ауырлықты белгілеңіз, содан кейін бұғаттаңыз.';

  @override
  String get caseActionErrorTriageRequired =>
      'Бұғаттау қолданылмады: өтініштің ауырлығы алғашқы бағалауда белгіленбеген. Терезені жауып, оны алғашқы бағалау бөлімінде белгілеңіз.';

  @override
  String get caseTriageSubmit => 'Ауырлықты белгілеу';

  @override
  String caseTriageSaved(String severity) {
    return 'Ауырлық: $severity.';
  }

  @override
  String get caseTriageErrorClosed => 'Өтініш жабылған, бағалау мүмкін емес.';

  @override
  String get caseTriageErrorForbidden =>
      'Рөліңіз өтініштерді бағалауға мүмкіндік бермейді.';

  @override
  String get caseTriageErrorNotFound => 'Өтініш табылмады.';

  @override
  String get caseTriageError => 'Ауырлық сақталмады. Қайталап көріңіз.';

  @override
  String get caseInterimBannerTitle => 'Уақытша шара қажет';

  @override
  String get caseInterimBannerMessage =>
      'S1 өтініші үшін уақытша шара қажет: мазмұнды жасыру немесе тексеруге дейін тоқтата тұру. Шара қолданылғанша өтініш белгіленген болып қалады.';

  @override
  String get caseInterimDialogTitle => 'Уақытша шара қажет';

  @override
  String get caseInterimDialogDescription =>
      'S1 өтініші үшін уақытша шара дереу қажет: мазмұнды жасыру немесе тексеруге дейін тоқтата тұру. Кейінірек қолдансаңыз, шара қолданылғанша өтініш белгіленген болып қалады.';

  @override
  String get caseInterimDialogLater => 'Кейін қолдану';

  @override
  String get caseActionApplyButton => 'Әрекетті қолдану';

  @override
  String get caseActionDialogTitle => 'Әрекетті қолдану';

  @override
  String get caseActionDialogDescription =>
      'Пайдаланушы ереже, фактілер және шағымдану жолы туралы хабарлама алады. Әрекет журналға жазылады, оны өңдеуге немесе жоюға болмайды.';

  @override
  String get caseActionInterimDialogTitle => 'Уақытша шараны қолдану';

  @override
  String get caseActionInterimDialogDescription =>
      'Мазмұнды жасырыңыз немесе аккаунтты қарауға дейін тоқтатыңыз. Әрекет уақытша шара ретінде жазылады.';

  @override
  String get caseActionRestoreDialogTitle => 'Қалпына келтіру';

  @override
  String caseActionRestoreDialogDescription(String action) {
    return 'Бұрынғы әрекетті кері қайтарады: $action.';
  }

  @override
  String get caseActionSubmit => 'Қолдану';

  @override
  String get caseActionRestoreSubmit => 'Қалпына келтіру';

  @override
  String get caseActionCancel => 'Бас тарту';

  @override
  String get caseActionTypeLabel => 'Әрекет';

  @override
  String get caseActionTypePlaceholder => 'Әрекетті таңдаңыз';

  @override
  String get caseActionChoiceApproveEvent => 'Кездесуді мақұлдау';

  @override
  String get caseActionChoiceDeclineEvent => 'Кездесуден бас тарту';

  @override
  String get caseActionChoiceHideContent => 'Мазмұнды жасыру';

  @override
  String get caseActionChoiceRemoveContent => 'Мазмұнды жою';

  @override
  String get caseActionChoiceHideProfilePhoto => 'Профиль суретін жасыру';

  @override
  String get caseActionChoiceUnpublishEvent => 'Кездесуді жариялаудан алу';

  @override
  String get caseActionChoiceCancelEvent => 'Кездесуді бас тарту';

  @override
  String get caseActionChoiceWarn => 'Пайдаланушыны ескерту';

  @override
  String get caseActionChoiceRestrict => 'Пайдаланушыны шектеу';

  @override
  String get caseActionChoiceSuspend => 'Аккаунтты тоқтата тұру';

  @override
  String get caseActionChoiceBan => 'Біржола бұғаттау';

  @override
  String get caseActionChoiceRestore => 'Қалпына келтіру';

  @override
  String get caseActionChoiceLiftAutomatedDecision =>
      'Автоматты шешімді алып тастау';

  @override
  String get caseActionRuleLabel => 'Ереже';

  @override
  String get caseActionRulePlaceholder => 'Ережені таңдаңыз';

  @override
  String get caseActionRuleLabelOptional => 'Ереже (міндетті емес)';

  @override
  String get caseActionRuleHelper => 'Пайдаланушыға көрсетіледі.';

  @override
  String get caseActionReasonLabel => 'Негіздеме';

  @override
  String get caseActionReasonLabelOptional => 'Негіздеме (міндетті емес)';

  @override
  String get caseActionReasonHelper =>
      'Негізге алынған фактілер. Оларды пайдаланушы көреді.';

  @override
  String get caseActionRestrictionLabel => 'Шектеу';

  @override
  String get caseActionRestrictionNoPublicEvents =>
      'Жария кездесу құруға тыйым';

  @override
  String get caseActionRestrictionApprovalOnly => 'Тек өтінім бойынша қатысу';

  @override
  String get caseActionRestrictionInvitationCooldown => 'Шақыруларға үзіліс';

  @override
  String get caseActionDurationLabel => 'Мерзімі, күн';

  @override
  String caseActionDurationHelper(int min, int max) {
    return '$min бастап $max күнге дейін.';
  }

  @override
  String get caseActionEvidenceLabel => 'Дәлелге сілтеме (міндетті емес)';

  @override
  String get caseActionEvidenceHelper => 'Скриншот, құжат немесе сілтеме.';

  @override
  String get caseActionAuthorityLabel =>
      'Орган нұсқамасының нөмірі (міндетті емес)';

  @override
  String get caseActionAuthorityHelper =>
      'Мазмұн органның нұсқамасымен жойылса, толтырыңыз. Нұсқаманың мерзімін негіздемеде көрсетіңіз.';

  @override
  String get caseActionFollowUpLabel =>
      'Иесінің аккаунтын да тоқтата тұру (P19)';

  @override
  String get caseActionFollowUpDurationLabel => 'Тоқтата тұру, күн';

  @override
  String get caseActionNoticeBanTitle => 'Мерзімсіз бұғаттау';

  @override
  String get caseActionNoticeBanCooling =>
      'Өтініш S1 болмаса, бұғаттау 24 сағаттық күтуден кейін күшіне енеді. Оған дейін жоспарланған болып көрсетіледі.';

  @override
  String get caseActionNoticeBanImmediate =>
      'S1 өтінішінде бұғаттау бірден күшіне енеді.';

  @override
  String get caseActionNoticeSuspendTitle => 'Аккаунтты тоқтата тұру';

  @override
  String get caseActionNoticeSuspend =>
      'Пайдаланушының болашақ жарияланған кездесулері жарияланымнан алынады, қатысушыларға хабарланады, чаттар қатырылады. Аккаунт тек шектеулі сеансты пайдалана алады.';

  @override
  String get caseActionErrorRule => 'Әрекет сілтейтін ережені таңдаңыз.';

  @override
  String get caseActionErrorReason => 'Негіздемені жазыңыз.';

  @override
  String get caseActionErrorRestriction => 'Шектеуді таңдаңыз.';

  @override
  String caseActionErrorDuration(int min, int max) {
    return '$min бастап $max күнге дейін енгізіңіз.';
  }

  @override
  String get caseActionErrorTitle => 'Әрекет қолданылмады';

  @override
  String get caseActionError => 'Қайталап көріңіз.';

  @override
  String get caseActionErrorForbidden =>
      'Рөліңіз әрекеттерді қолдануға мүмкіндік бермейді.';

  @override
  String get caseActionErrorClosed => 'Өтініш жабылған.';

  @override
  String get caseActionErrorNotRevertible =>
      'Бұл әрекетті қалпына келтіруге болмайды.';

  @override
  String get caseActionErrorAlreadyReverted =>
      'Бұл әрекет бұрын қалпына келтірілген.';

  @override
  String get caseActionErrorTargetNotFound =>
      'Нысан табылмады. Ол жойылған болуы мүмкін.';

  @override
  String get caseActionErrorTargetMismatch =>
      'Бұл әрекет нысанға сәйкес келмейді.';

  @override
  String get caseActionErrorConflict =>
      'Кездесу өзгерген. Өтініш жаңартылды. Оны қарап шығып, әрекетті қайта қолданыңыз.';

  @override
  String get caseActionErrorNotFound => 'Өтініш табылмады.';

  @override
  String caseActionApplied(String action) {
    return 'Қолданылды: $action.';
  }

  @override
  String caseActionFollowUpFailed(String reason) {
    return 'Бірінші әрекет қолданылды, ал тоқтата тұру қолданылмады. $reason';
  }

  @override
  String caseActionFromTo(String start, String end) {
    return '$start бастап $end дейін';
  }

  @override
  String caseActionScheduledFor(String date) {
    return 'Күшіне енеді: $date';
  }

  @override
  String caseActionEvidence(String ref) {
    return 'Дәлел: $ref';
  }

  @override
  String caseActionAuthorityOrder(String ref) {
    return 'Орган нұсқамасы: $ref';
  }

  @override
  String caseActionRejected(String date) {
    return 'Қолданылмады: нысан өзгерді ($date)';
  }

  @override
  String caseActionRestriction(String kind) {
    return 'Шектеу: $kind';
  }

  @override
  String get caseActionRestoreButton => 'Қалпына келтіру';

  @override
  String caseActionRestoreSemantics(String action) {
    return 'Қалпына келтіру: $action';
  }

  @override
  String get caseInterimDialogApply => 'Уақытша шараны қолдану';

  @override
  String get caseInterimBannerAction => 'Уақытша шараны қолдану';

  @override
  String get moderationRuleP1 => 'Зорлық-зомбылық, терроризм, экстремизм';

  @override
  String get moderationRuleP2 => 'Өшпенділікті қоздыру';

  @override
  String get moderationRuleP3 => 'Сепаратизм';

  @override
  String get moderationRuleP4 => 'Суицид пен есірткіні насихаттау';

  @override
  String get moderationRuleP5 => 'Порнография және жыныстық қызметтер';

  @override
  String get moderationRuleP6 => 'Алаяқтық және алдау';

  @override
  String get moderationRuleP7 => 'Көрінеу жалған ақпарат';

  @override
  String get moderationRuleP8 => 'Заңмен қорғалатын құпиялар';

  @override
  String get moderationRuleP9 => 'Тыйым салынған жарнама';

  @override
  String get moderationRuleP10 => 'Жарияланбаған төлем';

  @override
  String get moderationRuleP11 => 'Саяси жиналыстар';

  @override
  String get moderationRuleP12 => 'Қудалау, қорқыту, деректерді жария ету';

  @override
  String get moderationRuleP13 => 'Кемсітушілік';

  @override
  String get moderationRuleP14 => 'Қару және қауіпті әрекеттер';

  @override
  String get moderationRuleP15 => 'Спам';

  @override
  String get moderationRuleP16 => 'Басқа адамның атынан әрекет ету';

  @override
  String get moderationRuleP17 => 'Шектеулерден жалтару';

  @override
  String get moderationRuleP18 => 'Кәмелетке толмағандар';

  @override
  String get moderationRuleP19 =>
      'Танысуға немесе жыныстық қарым-қатынасқа арналған кездесу';

  @override
  String get moderationRuleR1 => 'Қауіп немесе қауіпті мінез-құлық';

  @override
  String get moderationRuleR2 => 'Кәмелетке толмаған болуы мүмкін';

  @override
  String get moderationRuleR3 => 'Жыныстық мазмұн немесе қызмет ұсыну';

  @override
  String get moderationRuleR4 => 'Алаяқтық, жасырын ақша, фишинг';

  @override
  String get moderationRuleR5 => 'Заңсыз мазмұн';

  @override
  String get moderationRuleR6 => 'Қудалау немесе аңдып жүру';

  @override
  String get moderationRuleR7 => 'Кемсітушілік';

  @override
  String get moderationRuleR8 => 'Тыйым салынған жарнама';

  @override
  String get moderationRuleR9 =>
      'Ұйымдастырушы келмеді немесе кездесу карточкасынан өзгеше';

  @override
  String get moderationRuleR10 => 'Қатысушының жүйелі түрде келмеуі';

  @override
  String get moderationRuleR11 => 'Спам';

  @override
  String get moderationRuleR12 => 'Басқа адамның атынан әрекет ету';

  @override
  String get moderationRuleR13 => 'Менің суретім келісімсіз';

  @override
  String get moderationRuleR14 => 'Саяси жиналыс';

  @override
  String get moderationRuleR15 => 'Платформа әрекеті';

  @override
  String get moderationRuleR16 => 'Басқа';

  @override
  String get moderationRuleR17 =>
      'Танысуға немесе жыныстық қарым-қатынасқа арналған кездесу';

  @override
  String get caseReplyIntro =>
      'Шешімді және үлгіні таңдаңыз, содан кейін мәтінді шағым иесінің тілінде өңдеп, жіберіңіз.';

  @override
  String get caseReplyOutcomeGroup => 'Шағымның қорытындысы';

  @override
  String get caseReplyOutcomeActionTakenHint =>
      'Осы өтініш бойынша әрекет қажет.';

  @override
  String get caseReplyOutcomeNoViolationHint =>
      'Шағым иесіне бұзушылық табылмағаны хабарланады.';

  @override
  String get caseReplyTemplateLabel => 'Үлгі';

  @override
  String get caseReplyTemplatePlaceholder => 'Үлгіні таңдаңыз';

  @override
  String get caseReplyTemplatesLoading => 'Үлгілер жүктелуде';

  @override
  String get caseReplyTemplatesError =>
      'Жауап үлгілерін жүктеу мүмкін болмады.';

  @override
  String get caseReplyTemplatesRetry => 'Қайталау';

  @override
  String get caseReplyTextLabel => 'Жауап мәтіні';

  @override
  String get caseReplyTextHelper =>
      'Шағым иесі бұл мәтінді қолданбада көреді. Оны шағым иесінің тілінде өңдеңіз.';

  @override
  String get caseReplyErrorPlaceholder =>
      'Жауапты жібермес бұрын жақшадағы бөліктерді толтырыңыз.';

  @override
  String caseReplyErrorTooLong(int max) {
    return 'Жауап $max таңбадан ұзын.';
  }

  @override
  String get caseReplyGroupLabel => 'Осы нысан бойынша әр шағым иесіне жіберу';

  @override
  String caseReplyGroupHelper(int count) {
    return 'Бұл топта $count шағым бар. Әр шағым иесі жауап алады, ол әр өтінішке жазылады.';
  }

  @override
  String get caseReplyBadFaithLabel => 'Арам ниетті шағым ретінде белгілеу';

  @override
  String get caseReplyBadFaithHelper =>
      'Бір пайдаланушыға қайталанған негізсіз шағымдар шағым иесінің бұзушылығы болып саналады.';

  @override
  String caseReplyEmailNote(String email) {
    return 'Бұл қонақтың шағымы. Жауап $email электрондық поштасына жіберіледі.';
  }

  @override
  String get caseReplyEmailNoteNoAddress =>
      'Бұл қонақтың шағымы. Жауап электрондық пошта арқылы жіберіледі.';

  @override
  String get caseReplyReportedUserNote =>
      'Шағым жасалған пайдаланушы шара туралы тек әрекет хабарландыруы арқылы біледі, бұл жауап арқылы емес.';

  @override
  String get caseReplySubmit => 'Жауапты жіберу';

  @override
  String get caseReplyErrorTitle => 'Жауап жіберілмеді';

  @override
  String get caseReplyErrorForbidden =>
      'Рөліңіз жауап жіберуге мүмкіндік бермейді.';

  @override
  String get caseReplyErrorNotAllowed =>
      'Бұл өтінішке қазір жауап беру мүмкін емес. Ол жаңартылды.';

  @override
  String get caseReplyErrorActionRequired =>
      '«Шара қабылданды» үшін өтініш бойынша кемінде бір әрекет қажет. Алдымен әрекетті қолданыңыз немесе «Бұзушылық табылмады» таңдаңыз.';

  @override
  String get caseReplyErrorTemplate => 'Үлгі табылмады. Басқасын таңдаңыз.';

  @override
  String get caseReplyErrorClosed => 'Өтініш жабылған.';

  @override
  String get caseReplyErrorInvalid =>
      'Жауап дұрыс толтырылмаған. Үлгі мен мәтінді тексеріңіз.';

  @override
  String get caseReplyError =>
      'Жауапты жіберу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get caseReplySentSnackbar =>
      'Жауап жіберілді. Шағым иесі күйді қолданбада көреді.';

  @override
  String get caseReplySentSnackbarGuest =>
      'Жауап электрондық пошта арқылы жіберілді.';

  @override
  String get caseReplySentSnackbarGroup =>
      'Жауап осы нысан бойынша әр шағым иесіне жіберілді.';

  @override
  String get caseReplyVisibleInApp =>
      'Шағым иесі бұл күйді және жауапты қолданбада көреді.';

  @override
  String caseReplySentByEmail(String email) {
    return 'Жауап $email электрондық поштасына жіберілді.';
  }

  @override
  String get caseReplySentByEmailNoAddress =>
      'Жауап электрондық пошта арқылы жіберілді.';

  @override
  String get caseEventReviewTitle => 'Жарияланғанға дейінгі модерация';

  @override
  String get caseEventReviewPostTitle => 'Жарияланғаннан кейінгі модерация';

  @override
  String get caseEventReviewLoading =>
      'Іс-шара модерациясының деректері жүктелуде';

  @override
  String get caseEventReviewErrorTitle =>
      'Іс-шара модерациясының деректерін жүктеу мүмкін болмады';

  @override
  String get caseEventReviewErrorDescription =>
      'Іс-шара бойынша себептер мен мерзімдер көрсетілмеген. Қайталап көріңіз.';

  @override
  String get caseEventReviewForbidden =>
      'Іс-шара модерациясы сіздің рөліңізге қолжетімді емес.';

  @override
  String get caseEventReviewFactState => 'Іс-шара күйі';

  @override
  String get caseEventReviewFactReasons => 'Модерация себептері';

  @override
  String get caseEventReviewFactRequested => 'Модерацияға жіберілді';

  @override
  String get caseEventReviewFactTarget => 'Шешімнің мақсатты уақыты';

  @override
  String get caseEventReviewFactMaximum => 'Шешімнің шекті уақыты';

  @override
  String get caseEventStateDraft => 'Жоба';

  @override
  String get caseEventStateUnderReview => 'Модерацияда';

  @override
  String get caseEventStatePublished => 'Жарияланды';

  @override
  String get caseEventStateHidden => 'Жасырылды';

  @override
  String get caseEventStateCancelled => 'Бас тартылды';

  @override
  String get caseEventStateCompleted => 'Аяқталды';

  @override
  String get caseEventReasonPilot => 'Жария іс-шараның пилоттық модерациясы';

  @override
  String get caseEventReasonTwoPerson => 'Екі адамға арналған жария іс-шара';

  @override
  String get caseEventReasonGenderRestricted => 'Жынысы бойынша шектеу';

  @override
  String get caseEventReasonStopWordAmbiguous =>
      'Тыйым салынған сөзбен түсініксіз сәйкестік';

  @override
  String get caseEventReasonStopWordAutoHidden =>
      'Тыйым салынған сөзге сәйкестіктен кейін жасырылды';

  @override
  String get caseEventReviewAlwaysTitle => 'Әрдайым модерацияда';

  @override
  String get caseEventReviewAlwaysMessage =>
      'Екі адамға арналған жария іс-шаралар, жынысы бойынша шектеуі бар іс-шаралар және тыйым салынған сөздермен түсініксіз сәйкестіктер 24 сағаттан кейін де, тәжірибелі ұйымдастырушыларда да модерацияда қалады.';

  @override
  String get caseEventReviewFlaggedTitle =>
      'Автоматты түрде мақұлданды, жарияланғаннан кейінгі модерацияға белгіленді';

  @override
  String get caseEventReviewFlaggedMessage =>
      'Шешім уақытында қабылданбады, іс-шара жарияланды. Бұл модерацияны жабу үшін оны жарияланған күйде қалдырыңыз немесе «Қабылданған шаралар» бөлімінде шара қолданыңыз.';

  @override
  String get caseEventReviewPublishedTitle => 'Осы уақытта жарияланды';

  @override
  String get caseEventReviewPublishedMessage =>
      'Іс-шара енді шешімді күтпейді. Оны жарияланғаннан кейін қараңыз: «Қабылданған шаралар» бөлімінде шара қолданыңыз.';

  @override
  String get caseEventReviewApprove => 'Іс-шараны мақұлдау';

  @override
  String get caseEventReviewDecline => 'Іс-шарадан бас тарту';

  @override
  String get caseEventReviewKeep => 'Жарияланған күйде қалдыру';

  @override
  String get caseEventReviewApproveTitle => 'Іс-шараны мақұлдау';

  @override
  String get caseEventReviewApproveDescription =>
      'Іс-шара жарияланады, ұйымдастырушыға хабарлама жіберіледі. Ереже мен себеп міндетті емес.';

  @override
  String get caseEventReviewApproveSubmit => 'Іс-шараны мақұлдау';

  @override
  String get caseEventReviewDeclineTitle => 'Іс-шарадан бас тарту';

  @override
  String get caseEventReviewDeclineDescription =>
      'Іс-шара жобаға оралады, ұйымдастырушыға хабарлама жіберіледі. Ереже мен себеп міндетті.';

  @override
  String get caseEventReviewDeclineSubmit => 'Іс-шарадан бас тарту';

  @override
  String get caseEventReviewKeepTitle =>
      'Жарияланғаннан кейінгі модерацияны жабу';

  @override
  String get caseEventReviewKeepDescription =>
      'Іс-шара жарияланған күйде қалады, шара қолданылмайды. Ереже мен себеп міндетті емес.';

  @override
  String get caseEventReviewKeepSubmit => 'Жарияланған күйде қалдыру';

  @override
  String get caseAppealTitle => 'Апелляция';

  @override
  String get caseAppealNoText => 'Пайдаланушы апелляцияға мәтін қоспаған.';

  @override
  String get caseAppealFactSubject => 'Даулалған шешім';

  @override
  String get caseAppealFactDecidedBy => 'Шешімді қабылдаған';

  @override
  String get caseAppealDecidedByNone => 'Қызметкер емес (автоматты)';

  @override
  String get caseAppealFactTarget => 'Шешімнің мақсатты уақыты';

  @override
  String get caseAppealFactMaximum => 'Шешімнің ең соңғы уақыты';

  @override
  String get caseAppealFactOutcome => 'Апелляция қорытындысы';

  @override
  String get caseAppealSubjectCaseReply => 'Шағымға жауап';

  @override
  String get caseAppealSubjectModerationDecision => 'Модерация шешімі';

  @override
  String get caseAppealSubjectAutomatedDecision => 'Автоматты шешім';

  @override
  String get caseAppealOutcomeUpheld => 'Қанағаттандырылды';

  @override
  String get caseAppealOutcomeRejected => 'Қабылданбады';

  @override
  String get caseAppealOutcomeResolved => 'Қаралды';

  @override
  String get caseAppealDecideButton => 'Апелляция бойынша шешім қабылдау';

  @override
  String get caseAppealOpenOriginal => 'Бастапқы өтінішті ашу';

  @override
  String get caseAppealDialogTitle => 'Апелляция бойынша шешім';

  @override
  String get caseAppealDialogDescription =>
      'Апелляция қанағаттандырылса, шара бірден бұзылады, пайдаланушыға хабарланады. Қабылданбаса, шара қалады. Жауап пайдаланушыға жіберіледі.';

  @override
  String get caseAppealOutcomeGroup => 'Апелляция бойынша шешім';

  @override
  String get caseAppealOutcomeUpheldHint => 'Даулалған шара бірден бұзылады.';

  @override
  String get caseAppealOutcomeRejectedHint => 'Даулалған шара қалады.';

  @override
  String get caseAppealReasonHelper =>
      'Сіз сүйенген фактілер. Олар шараны бұзумен бірге сақталады.';

  @override
  String get caseAppealReplyHelper =>
      'Пайдаланушы бұл мәтінді қолданбада көреді. Оны пайдаланушы тілінде түзетіңіз.';

  @override
  String get caseAppealSubmit => 'Шешімді жіберу';

  @override
  String get caseAppealErrorTemplateMissing => 'Үлгіні таңдаңыз.';

  @override
  String get caseAppealErrorTextMissing => 'Жауап мәтінін жазыңыз.';

  @override
  String get caseAppealErrorTitle => 'Апелляция бойынша шешім қабылданбады';

  @override
  String get caseAppealErrorForbidden =>
      'Рөліңіз апелляция бойынша шешім қабылдауға рұқсат бермейді.';

  @override
  String caseAppealErrorPause(String time) {
    return 'Бұл өз шешіміңізге апелляция. Оған $time бастап шешім қабылдауға болады, ол бөлек отырыста қаралады.';
  }

  @override
  String get caseAppealErrorPauseNoTime =>
      'Бұл өз шешіміңізге апелляция. Оған әзірге шешім қабылдауға болмайды.';

  @override
  String get caseAppealErrorNotAnAppeal =>
      'Бұл өтінішті қазір апелляция ретінде шешуге болмайды. Ол қайта жүктелді.';

  @override
  String get caseAppealErrorClosed =>
      'Апелляция бойынша шешім қабылданған. Өтініш қайта жүктелді.';

  @override
  String get caseAppealError =>
      'Апелляция бойынша шешім қабылдау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get caseAppealDecidedUpheld =>
      'Апелляция қанағаттандырылды. Шара бұзылды, пайдаланушыға жауап жіберілді.';

  @override
  String get caseAppealDecidedRejected =>
      'Апелляция қабылданбады. Пайдаланушыға жауап жіберілді.';

  @override
  String get caseAutomatedTitle => 'Автоматты шешімдер';

  @override
  String get caseAutomatedIntro =>
      'Жүйе пайдаланушыға шағымдар мен шақыруларды санау бойынша қолданған шаралар. Бұзу бірден күшіне енеді.';

  @override
  String get caseAutomatedNoUser =>
      'Бұл өтініштің пайдаланушысы белгісіз, сондықтан автоматты шешімдер көрсетілмейді.';

  @override
  String get caseAutomatedLoading => 'Автоматты шешімдер жүктелуде';

  @override
  String get caseAutomatedErrorTitle =>
      'Автоматты шешімдерді жүктеу мүмкін болмады';

  @override
  String get caseAutomatedErrorDescription =>
      'Тізім көрсетілмеді. Қайталап көріңіз.';

  @override
  String get caseAutomatedForbidden =>
      'Автоматты шешімдер рөліңізге қолжетімсіз.';

  @override
  String get caseAutomatedEmpty =>
      'Жүйе бұл пайдаланушыға автоматты шешім қолданбаған.';

  @override
  String get caseAutomatedListLabel => 'Пайдаланушының автоматты шешімдері';

  @override
  String get caseAutomatedTypeApprovalOnlyJoining =>
      'Тек мақұлдау арқылы қосылу';

  @override
  String get caseAutomatedTypeInvitationCooldown => 'Шақырулардағы үзіліс';

  @override
  String get caseAutomatedTypeEventAutoHide =>
      'Іс-шара автоматты түрде жасырылды';

  @override
  String caseAutomatedLine(String type, String status) {
    return '$type: $status';
  }

  @override
  String get caseAutomatedStatusApplied => 'әрекет етеді';

  @override
  String get caseAutomatedStatusLifted => 'бұзылды';

  @override
  String caseAutomatedMetricPercent(int value, int threshold) {
    return '$value % шегі $threshold % кезінде';
  }

  @override
  String caseAutomatedMetricCount(int value, int threshold) {
    return '$value, шегі $threshold';
  }

  @override
  String caseAutomatedEnds(String time) {
    return '$time аяқталады';
  }

  @override
  String caseAutomatedLiftedByAppeal(String time) {
    return '$time қанағаттандырылған апелляция бойынша бұзылды';
  }

  @override
  String caseAutomatedLiftedByModerator(String time) {
    return '$time модератор бұзды';
  }

  @override
  String get caseAutomatedLift => 'Бұзу';

  @override
  String caseAutomatedLiftSemantics(String type) {
    return 'Бұзу: $type';
  }

  @override
  String get caseAutomatedLiftTitle => 'Автоматты шешімді бұзу';

  @override
  String get caseAutomatedLiftDescription =>
      'Шара бірден тоқтайды, пайдаланушыға хабарланады. Ереже мен себеп міндетті.';

  @override
  String get caseAutomatedLiftSubmit => 'Шешімді бұзу';

  @override
  String get caseAutomatedErrorAlreadyLifted =>
      'Бұл автоматты шешім бұрын бұзылған.';

  @override
  String get caseAutomatedErrorNotFound => 'Автоматты шешім табылмады.';

  @override
  String inviteFileHeading(String sender) {
    return 'Шақырулар: $sender';
  }

  @override
  String get inviteFileStatusOpen => 'Ашық';

  @override
  String get inviteFileStatusDecided => 'Шешілді';

  @override
  String get inviteFileStatusReplied => 'Шағымданушыларға жауап берілді';

  @override
  String get inviteFileStatusClosed => 'Жабық';

  @override
  String get inviteFileDecisionNoViolation => 'Бұзушылық жоқ';

  @override
  String get inviteFileDecisionWarning => 'Ескерту';

  @override
  String get inviteFileDecisionCooldown => 'Шақыруларға үзіліс';

  @override
  String get inviteFileSectionOverview => 'Файл';

  @override
  String get inviteFileFactSender => 'Жіберуші';

  @override
  String get inviteFileFactOpened => 'Ашылды';

  @override
  String get inviteFileFactReports => 'Шағымдар';

  @override
  String get inviteFileFactNearestDue => 'Жақын заңды мерзім';

  @override
  String get inviteFileFactDecision => 'Шешім';

  @override
  String get inviteFileFactDecidedAt => 'Шешілген уақыты';

  @override
  String get inviteFileOpenProfile => 'Жіберуші профилін ашу';

  @override
  String get inviteFileSectionHistory => 'Жіберушінің шақыру тарихы';

  @override
  String get inviteFileFactSentTotal => 'Жіберілген шақырулар';

  @override
  String get inviteFileFactSentMonth => 'Соңғы 30 күнде жіберілген';

  @override
  String get inviteFileFactReportedMonth => 'Соңғы 30 күндегі шағымдар';

  @override
  String get inviteFileCooldownsLabel => 'Шақыруларға үзілістер';

  @override
  String get inviteFileCooldownsEmpty => 'Бұрынғы үзілістер болмаған.';

  @override
  String inviteFileCooldownLine(String source, String state) {
    return 'Үзіліс: $source ($state)';
  }

  @override
  String get inviteFileCooldownSourceAutomated => 'автоматты';

  @override
  String get inviteFileCooldownSourceModerator => 'модератор';

  @override
  String get inviteFileCooldownActive => 'күшінде';

  @override
  String get inviteFileCooldownEnded => 'аяқталды';

  @override
  String inviteFileCooldownPeriod(String from, String until) {
    return '$from бастап $until дейін';
  }

  @override
  String get inviteFileSectionRestrictions => 'Бұрынғы шектеулер';

  @override
  String get inviteFileRestrictionsLabel => 'Жіберушінің бұрынғы шектеулері';

  @override
  String get inviteFileRestrictionsEmpty => 'Бұрынғы шектеулер жоқ.';

  @override
  String get inviteFileSectionReports => 'Осы файлдағы шағымдар';

  @override
  String get inviteFileReportsNote =>
      'Бір шешім әр шағымданушыға жауап береді. Жіберуші кім шағымданғанын көрмейді.';

  @override
  String get inviteFileReportsTableLabel => 'Шақыру файлының шағымдары';

  @override
  String get inviteFileReportsEmptyTitle => 'Файлда шағым жоқ';

  @override
  String get inviteFileReportsEmptyDescription => 'Файлда шағым жоқ.';

  @override
  String get inviteFileSectionDecision => 'Шешім';

  @override
  String get inviteFileDecideButton => 'Шешім қабылдау';

  @override
  String get inviteFileDecisionDecided =>
      'Файл шешілді. Жаңа шағым жаңа файл ашады.';

  @override
  String get inviteFileDecisionReadOnly =>
      'Рөліңіз файлды оқи алады, бірақ шешім қабылдай алмайды.';

  @override
  String get inviteFileAutomatedTitle =>
      'Автоматты үзіліс қазірдің өзінде күшінде';

  @override
  String inviteFileAutomatedMessage(String until) {
    return '30 күндегі үшінші шағым $until дейін үзіліс бастады. «Шақыруларға үзіліс» оны екінші әрекетсіз растайды, шағымданушылар тек «Шара қабылданды» жауабын алады.';
  }

  @override
  String get inviteFileDialogTitle => 'Шақыру файлы бойынша шешім';

  @override
  String get inviteFileDialogDescription =>
      'Файлдағы барлық шағымға бір шешім. Әр шағымданушы жауап алады, жіберуші кім шағымданғанын білмейді.';

  @override
  String get inviteFileDecisionGroup => 'Файл бойынша шешім';

  @override
  String get inviteFileHintNoViolation =>
      'Шағымданушыларға бұзушылық табылмағаны айтылады. Жіберушіге хабарланбайды.';

  @override
  String get inviteFileHintWarning =>
      'Жіберуші шағымданушыларды және шақыруларды атамайтын ескерту алады.';

  @override
  String get inviteFileHintCooldown =>
      'Жіберуші таңдалған күндер бойы шақыру жібере алмайды.';

  @override
  String get inviteFileDaysLabel => 'Үзіліс, күн';

  @override
  String get inviteFileDaysHelper => '7-ден 30 күнге дейін.';

  @override
  String get inviteFileErrorDays => '7-ден 30-ға дейінгі бүтін сан енгізіңіз.';

  @override
  String get inviteFileConfirmAutomated =>
      'Автоматты үзіліс өзгеріссіз қалады. Екінші әрекет жасалмайды.';

  @override
  String get inviteFileReasonHelper =>
      'Жіберушіге хабарлама үшін фактілер. Шағымданушыны атамаңыз.';

  @override
  String get inviteFileTemplateHelper =>
      'Шағымданушылар осы жауапты алады. Онда тек «Шара қабылданды» немесе «Бұзушылық табылмады» айтылады.';

  @override
  String get inviteFileTemplatePreview => 'Әр шағымданушыға жауап';

  @override
  String get inviteFileSubmit => 'Шешімді жіберу';

  @override
  String get inviteFileErrorTemplate => 'Үлгіні таңдаңыз.';

  @override
  String get inviteFileErrorTitle => 'Файл шешілмеді';

  @override
  String get inviteFileErrorForbidden =>
      'Рөліңіз шақыру файлдары бойынша шешім қабылдауға рұқсат бермейді.';

  @override
  String get inviteFileErrorAlreadyDecided =>
      'Бұл файл бұрын шешілген. Ол қайта жүктелді.';

  @override
  String get inviteFileErrorDuration =>
      'Үзіліс 7-ден 30 күнге дейін созылуы керек.';

  @override
  String get inviteFileErrorNotFound => 'Шақыру файлы табылмады.';

  @override
  String get inviteFileError =>
      'Шешімді жіберу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get inviteFileDecidedSnackbar =>
      'Файл шешілді. Әр шағымданушыға жауап берілді.';

  @override
  String get inviteFileNotFoundTitle => 'Шақыру файлы табылмады';

  @override
  String get inviteFileNotFoundDescription =>
      'Файл жойылған болуы мүмкін. Кезекке оралыңыз.';

  @override
  String get caseActionSuspectedMinorLabel => 'Кәмелетке толмағанға күдік';

  @override
  String get caseActionSuspectedMinorHelper =>
      'Жасты тексеруді 7 күнге бастайды. Пайдаланушының кездесулері жарияланымнан алынады. Пайдаланушы теріске шығармаса, аккаунт жойылады, телефон нөмірі 30 күнге белгіленеді.';

  @override
  String caseAgeCheckDue(String date) {
    return 'Жасты тексеру $date дейін';
  }

  @override
  String get caseAgeCheckEffects =>
      'Тексеру кезінде пайдаланушының кездесулері жарияланымнан алынған. Кәмелетке толмағаны расталса немесе 7 күнде шешім болмаса, аккаунт жойылады, телефон нөмірі 30 күнге белгіленеді.';

  @override
  String get caseAgeCheckOutcomeRefuted =>
      'Жасты тексеру: теріске шығарылды. Аккаунт қалпына келтірілді.';

  @override
  String get caseAgeCheckOutcomeConfirmed =>
      'Жасты тексеру: кәмелетке толмағаны расталды. Аккаунт жойылды, телефон нөмірі 30 күнге белгіленді.';

  @override
  String caseAgeCheckOutcomeExpired(String date) {
    return 'Жасты тексеру: $date дейін шешім болмады. Аккаунт жойылды, телефон нөмірі 30 күнге белгіленді.';
  }

  @override
  String get caseAgeCheckButton => 'Тексеру нәтижесін жазу';

  @override
  String caseAgeCheckSemantics(String action) {
    return 'Жасты тексеру нәтижесін жазу: $action';
  }

  @override
  String get caseAgeCheckDialogTitle => 'Жасты тексеру нәтижесі';

  @override
  String get caseAgeCheckDialogDescription =>
      '«Теріске шығарылды» аккаунтты қалпына келтіреді. «Кәмелетке толмағаны расталды» оны жойып, телефон нөмірін 30 күнге белгілейді.';

  @override
  String get caseAgeCheckOutcomeLabel => 'Нәтиже';

  @override
  String get caseAgeCheckOutcomePlaceholder => 'Нәтижені таңдаңыз';

  @override
  String get caseAgeCheckRefuted => 'Теріске шығарылды';

  @override
  String get caseAgeCheckConfirmedMinor => 'Кәмелетке толмағаны расталды';

  @override
  String get caseAgeCheckSubmit => 'Нәтижені жазу';

  @override
  String caseAgeCheckRecorded(String outcome) {
    return 'Жасты тексеру нәтижесі жазылды: $outcome.';
  }

  @override
  String get caseAgeCheckErrorTitle => 'Нәтиже жазылмады';

  @override
  String get caseAgeCheckError => 'Сәлден соң қайталаңыз.';

  @override
  String get caseAgeCheckErrorForbidden =>
      'Сіздің рөліңіз жасты тексеру нәтижесін жазуға рұқсат бермейді.';

  @override
  String get caseAgeCheckErrorNotPending =>
      'Бұл тексерудің нәтижесі жазылып қойған немесе тексеру аяқталған. Өтініш қайта жүктелді.';

  @override
  String get caseAgeCheckErrorNotFound => 'Бұл тоқтата тұру табылмады.';

  @override
  String get caseAgeCheckExpiredLabel => 'Мерзімі өтті';

  @override
  String get queueAgeReviews => 'Жасты тексеру';

  @override
  String get ageReviewsTitle => 'Жасты тексеру';

  @override
  String get ageReviewsTableLabel =>
      'Жасты тексеру: басқа туған күнмен қайта тіркелу';

  @override
  String get ageReviewsDescription =>
      'Тұлға белгіленген кезде басқа туған күнмен қайта тіркелуге әрекеттер. Күндерді тек қызметкерлер көреді.';

  @override
  String get ageReviewsFilterAll => 'Барлығы';

  @override
  String get ageReviewStatusOpen => 'Ашық';

  @override
  String get ageReviewStatusRefused => 'Бас тарту сақталды';

  @override
  String get ageReviewStatusAllowed => 'Тіркелуге рұқсат етілді';

  @override
  String get ageReviewsColumnAttempted => 'Жаңа туған күн';

  @override
  String get ageReviewsColumnFirst => 'Алғашқы туған күн';

  @override
  String get ageReviewsColumnReceived => 'Келіп түсті';

  @override
  String get ageReviewsColumnFlaggedUntil => 'Белгі мерзімі';

  @override
  String get ageReviewsColumnStatus => 'Күйі';

  @override
  String get ageReviewsColumnDecision => 'Шешім';

  @override
  String get ageReviewsEmptyTitle => 'Жасты тексеру жоқ';

  @override
  String get ageReviewsEmptyDescription =>
      'Ешкім басқа туған күнмен қайта тіркелуге әрекет жасаған жоқ.';

  @override
  String get ageReviewsEmptyFilteredDescription =>
      'Мұндай күйдегі тексеру жоқ.';

  @override
  String get ageReviewsErrorTitle => 'Жасты тексеру жүктелмеді';

  @override
  String get ageReviewsErrorDescription => 'Сәлден кейін қайталап көріңіз.';

  @override
  String get ageReviewsDateErased => 'Өшірілген';

  @override
  String ageReviewDecidedBy(String name, String date, String note) {
    return '$name, $date: $note';
  }

  @override
  String get ageReviewKeepRefusal => 'Бас тартуды сақтау';

  @override
  String get ageReviewAllowRegistration => 'Тіркелуге рұқсат ету';

  @override
  String ageReviewKeepSemantics(String date) {
    return '$date күнгі әрекет бойынша бас тартуды сақтау';
  }

  @override
  String ageReviewAllowSemantics(String date) {
    return '$date күнгі әрекет бойынша тіркелуге рұқсат ету';
  }

  @override
  String get ageReviewKeepTitle => 'Бас тартуды сақтау';

  @override
  String get ageReviewKeepDescription =>
      'Тұлғаның 30 күндік белгісі қалады. Шешім сіздің жазбаңызбен сақталады, оны өзгертуге болмайды.';

  @override
  String get ageReviewAllowTitle => 'Тіркелуге рұқсат ету';

  @override
  String get ageReviewAllowDescription =>
      'Тұлғаның белгісі алынады, адам қайта тіркеле алады. Шешім сіздің жазбаңызбен сақталады, оны өзгертуге болмайды.';

  @override
  String get ageReviewNoteLabel => 'Жазба';

  @override
  String get ageReviewNoteHelper => 'Шешімнің себебі. 5-тен 500 таңбаға дейін.';

  @override
  String get ageReviewNoteError => '5-тен 500 таңбаға дейін жазба жазыңыз.';

  @override
  String get ageReviewErrorTitle => 'Шешім сақталмады';

  @override
  String get ageReviewError => 'Сәлден кейін қайталап көріңіз.';

  @override
  String get ageReviewErrorForbidden =>
      'Сіздің рөліңіз жасты тексеру бойынша шешім қабылдауға мүмкіндік бермейді.';

  @override
  String get ageReviewErrorAlreadyDecided =>
      'Бұл тексеру бойынша шешім бұрын қабылданған. Тізім қайта жүктелді.';

  @override
  String get ageReviewErrorNotFound =>
      'Бұл тексеру табылмады. Тізім қайта жүктелді.';

  @override
  String get ageReviewDecidedKept => 'Бас тарту сақталды.';

  @override
  String get ageReviewDecidedAllowed => 'Тіркелуге рұқсат етілді.';

  @override
  String get queueRegisterCase => 'Өтінішті тіркеу';

  @override
  String get registerCaseTitle => 'Өтінішті тіркеу';

  @override
  String get registerCaseDescription =>
      'Қонақтың e-mail арқылы келген шағымын немесе өзіңіз тапқан жайтты енгізіңіз. Өтініш заңды мерзімімен кезекке түседі.';

  @override
  String get registerCaseSubmit => 'Тіркеу';

  @override
  String get registerCaseConfirm => 'Растау';

  @override
  String get registerCaseKindGroup => 'Өтініш түрі';

  @override
  String get registerCaseKindGuest => 'Қонақтың e-mail шағымы';

  @override
  String get registerCaseKindGuestHint =>
      '20 күндік мерзім хат келген уақыттан бастап есептеледі.';

  @override
  String get registerCaseKindStaff => 'Қызметкер анықтаған';

  @override
  String get registerCaseKindStaffHint =>
      'Мысалы, кәмелетке толмаған деп күдік. Өтініш берушіге жауап жіберілмейді.';

  @override
  String get registerCaseStaffNote =>
      'Өтініш қазір қабылданады, өтініш берушісі жоқ, сондықтан жауап жіберілмейді.';

  @override
  String get registerCaseEmailLabel => 'Қонақтың e-mail мекенжайы';

  @override
  String get registerCaseEmailHelper => 'Шағым келген мекенжай.';

  @override
  String get registerCaseErrorEmail => 'Дұрыс e-mail мекенжайын енгізіңіз.';

  @override
  String get registerCaseReceivedDateLabel => 'Алынған күні';

  @override
  String get registerCaseReceivedTimeLabel => 'Алынған уақыты';

  @override
  String get registerCaseReceivedHelper =>
      'Хат қашан келді. Болашақта болмауы керек.';

  @override
  String get registerCaseErrorReceivedAt =>
      'Алынған уақыт болашақта болмауы керек.';

  @override
  String get registerCaseTargetTypeLabel => 'Нысан';

  @override
  String get registerCaseTargetIdLabel => 'Нысан ID';

  @override
  String get registerCaseTargetIdHelper =>
      'Іс-шара, профиль, фото, хабарлама немесе шақыру идентификаторы.';

  @override
  String get registerCaseErrorTargetId => 'Нысан ID енгізіңіз (UUID).';

  @override
  String get registerCaseErrorTargetNotFound => 'Мұндай нысан табылмады.';

  @override
  String get registerCaseCategoryLabel => 'Санат';

  @override
  String get registerCaseCategoryPlaceholder => 'Санатты таңдаңыз';

  @override
  String get registerCaseCategoryHelper => 'R1–R17 шағым санаттарының бірі.';

  @override
  String get registerCaseErrorCategory => 'Санатты таңдаңыз.';

  @override
  String get registerCaseErrorCategoryNotAllowed =>
      'Бұл санат осы өтінішке жарамайды.';

  @override
  String get registerCaseDescriptionLabel => 'Сипаттама';

  @override
  String get registerCaseDescriptionHelper =>
      'Қонақ не жазды немесе сіз не таптыңыз.';

  @override
  String registerCaseErrorDescription(int min, int max) {
    return '$min–$max таңба жазыңыз.';
  }

  @override
  String get registerCaseErrorTitle => 'Өтініш тіркелмеді';

  @override
  String get registerCaseError => 'Сәлден кейін қайталап көріңіз.';

  @override
  String get registerCaseErrorForbidden =>
      'Рөліңіз өтініш тіркеуге рұқсат бермейді.';

  @override
  String get registerCaseErrorInvalid =>
      'E-mail мекенжайын, алынған уақытты және сипаттаманы түзетіңіз.';

  @override
  String registerCaseRegistered(String number, String due) {
    return '$number өтініші тіркелді. Заңды мерзімі: $due.';
  }

  @override
  String get casePoliceSection => 'Полицияға арыз';

  @override
  String get casePoliceLabel => 'Өтініш бойынша полицияға арыздар';

  @override
  String get casePoliceNone => 'Бұл өтініш бойынша полицияға арыз жазылмаған.';

  @override
  String get casePoliceImmutable =>
      'Жазбаларды өзгертуге немесе жоюға болмайды.';

  @override
  String get casePoliceRecordButton => 'Полицияға арызды жазу';

  @override
  String casePoliceEntry(String reference) {
    return 'Арыз $reference';
  }

  @override
  String casePoliceReportedAt(String time) {
    return 'Полицияға хабарланған уақыты $time';
  }

  @override
  String casePoliceNote(String note) {
    return 'Ескертпе: $note';
  }

  @override
  String get casePoliceDialogTitle => 'Полицияға арызды жазу';

  @override
  String get casePoliceDialogDescription =>
      'Қылмыстық кодекстің 434-бабындағы анық белгілі қылмыс үшін: кәмелетке толмағанның жыныстық қол сұғылмаушылығына қарсы дайындалған не жасалған ауыр қылмыс, аса ауыр қылмыс немесе дайындалған лаңкестік әрекет. Арыз Kezin-нен тыс кідіріссіз беріледі; оның нөмірі мен уақытын осында жазыңыз. Жазбаны өзгертуге немесе жоюға болмайды.';

  @override
  String get casePoliceRefLabel => 'Арыз нөмірі';

  @override
  String get casePoliceRefHelper =>
      'Полиция берген нөмір немесе белгі. 200 таңбаға дейін.';

  @override
  String get casePoliceErrorRef => 'Арыз нөмірін енгізіңіз, 200 таңбаға дейін.';

  @override
  String get casePoliceDateLabel => 'Арыз берілген күн';

  @override
  String get casePoliceTimeLabel => 'Арыз берілген уақыт';

  @override
  String get casePoliceConfirm => 'Растау';

  @override
  String get casePoliceErrorReportedAt =>
      'Арыз берілген уақыт болашақта болмауы керек.';

  @override
  String get casePoliceNoteLabel => 'Ескертпе (міндетті емес)';

  @override
  String get casePoliceNoteHelper => '1000 таңбаға дейін.';

  @override
  String get casePoliceErrorNote => 'Ескертпе 1000 таңбадан ұзын.';

  @override
  String get casePoliceSubmit => 'Арызды жазу';

  @override
  String get casePoliceErrorTitle => 'Арыз жазылмады';

  @override
  String get casePoliceError => 'Сәлден кейін қайталап көріңіз.';

  @override
  String get casePoliceErrorForbidden =>
      'Рөліңіз полицияға арызды жазуға рұқсат бермейді.';

  @override
  String get casePoliceErrorNotFound => 'Өтініш табылмады.';

  @override
  String get casePoliceErrorInvalid =>
      'Арыз нөмірін, уақытын және ескертпені түзетіңіз.';

  @override
  String get casePoliceRecorded => 'Полицияға арыз жазылды.';

  @override
  String get staffAlertsTitle => 'Хабарландырулар';

  @override
  String get staffAlertsTableLabel =>
      'Қызметкер хабарландырулары: мерзімдер, пайдаланушылар санының ескертуі, оқиғалар және төтенше әкімші әрекеттері';

  @override
  String get staffAlertsDescription =>
      'Мерзімнің 80 %-ы туралы, пайдаланушылар санының ерте ескертуі, оқиға бойынша кері санақ және төтенше әкімші әрекеттері туралы хабарландырулар; жаңалары жоғарыда.';

  @override
  String get staffAlertsFilterAll => 'Барлығы';

  @override
  String staffAlertsFilterUnread(int count) {
    return 'Оқылмаған ($count)';
  }

  @override
  String get staffAlertsColumnType => 'Түрі';

  @override
  String get staffAlertsColumnAlert => 'Хабарландыру';

  @override
  String get staffAlertsColumnReceived => 'Алынды';

  @override
  String get staffAlertsColumnStatus => 'Күйі';

  @override
  String get staffAlertsColumnActions => 'Әрекеттер';

  @override
  String get staffAlertUnread => 'Оқылмаған';

  @override
  String get staffAlertRead => 'Оқылған';

  @override
  String get staffAlertsEmptyTitle => 'Хабарландыру жоқ';

  @override
  String get staffAlertsEmptyUnreadTitle => 'Оқылмаған хабарландыру жоқ';

  @override
  String get staffAlertsEmptyDescription =>
      'Мерзімдер мен оқиғалар туралы хабарландырулар осында шығады.';

  @override
  String get staffAlertsErrorTitle => 'Хабарландырулар жүктелмеді';

  @override
  String get staffAlertsErrorDescription => 'Бір минуттан кейін қайталаңыз.';

  @override
  String get staffAlertTypeCaseDeadline80 => 'Өтініш мерзімінің 80 %-ы';

  @override
  String get staffAlertTypeCaseOverdue => 'Өтініш мерзімі өтті';

  @override
  String get staffAlertTypeEmergencyAdminActivity =>
      'Төтенше әкімші әрекеттері';

  @override
  String get staffAlertTypeDailyUsersThreshold =>
      'Пайдаланушылар саны ескертуі';

  @override
  String get staffAlertTypeIncidentRegistered => 'Оқиға тіркелді';

  @override
  String get staffAlertTypeIncidentDeadline75 => 'Оқиға мерзімінің 75 %-ы';

  @override
  String get staffAlertTypeIncidentOverdue => 'Оқиға мерзімі өтті';

  @override
  String get staffAlertTypeDeletionDueSoon => 'Жою мерзімі жақын';

  @override
  String get staffAlertTypeStaffAccountLocked => 'Тіркелгі бұғатталды';

  @override
  String get staffAlertTypeAgeReviewQueued => 'Жасты тексеру күтуде';

  @override
  String get staffAlertTypeAuditChainMismatch => 'Журналды тексеру сәтсіз';

  @override
  String get staffAlertTypeUnknown => 'Хабарландыру';

  @override
  String get staffAlertOpenCase => 'Өтінішті ашу';

  @override
  String get staffAlertOpenCaseGroup => 'Өтініштер тобын ашу';

  @override
  String get staffAlertOpenIncident => 'Оқиғаны ашу';

  @override
  String get staffAlertOpenUser => 'Пайдаланушыны ашу';

  @override
  String get staffAlertOpenUserCount => 'Пайдаланушылар санын ашу';

  @override
  String get staffAlertOpenAgeReviews => 'Жасты тексерулерді ашу';

  @override
  String staffAlertOpenSemantics(String title) {
    return 'Хабарландыруды ашу: $title';
  }

  @override
  String get staffAlertMarkRead => 'Оқылды деп белгілеу';

  @override
  String staffAlertMarkReadSemantics(String title) {
    return 'Оқылды деп белгілеу: $title';
  }

  @override
  String get staffAlertErrorForbidden =>
      'Рөліңіз хабарландыруларды ашуға рұқсат бермейді.';

  @override
  String get staffAlertErrorNotFound => 'Хабарландыру табылмады.';

  @override
  String get staffAlertError =>
      'Хабарландыруды оқылды деп белгілеу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get queueStaffAlerts => 'Хабарландырулар';

  @override
  String get queueStopWords => 'Тыйым сөздер';

  @override
  String get stopWordsTitle => 'Тыйым сөздер';

  @override
  String get stopWordsTableLabel =>
      'Тыйым сөздер: оқиғалар жарияланбай тұрып іріктелетін терминдер';

  @override
  String get stopWordsDescription =>
      'Оқиғалар жарияланбай тұрып іріктелетін қазақ, орыс және ағылшын тіліндегі терминдер. Нақты сәйкестік P19 ережесіне сілтеме жасап жариялауды қабылдамайды, түсініксіз сәйкестік оқиғаны қарауға жібереді.';

  @override
  String get stopWordsFilterAll => 'Барлығы';

  @override
  String get stopWordsAdd => 'Термин қосу';

  @override
  String get stopWordsColumnTerm => 'Термин';

  @override
  String get stopWordsColumnLanguage => 'Тіл';

  @override
  String get stopWordsColumnSeverity => 'Қатаңдық';

  @override
  String get stopWordsColumnAdded => 'Қосылған';

  @override
  String get stopWordsColumnUpdated => 'Өзгертілген';

  @override
  String get stopWordsColumnActions => 'Әрекеттер';

  @override
  String stopWordActionsSemantics(String term) {
    return '$term терминіне қатысты әрекеттер';
  }

  @override
  String get stopWordsEmptyTitle => 'Тыйым сөздер жоқ';

  @override
  String get stopWordsEmptyDescription => 'Бұл сүзгілерге сәйкес термин жоқ.';

  @override
  String get stopWordsEmptyUnfilteredDescription =>
      'Тізімде әзірге термин жоқ.';

  @override
  String get stopWordsErrorTitle => 'Тыйым сөздер жүктелмеді';

  @override
  String get stopWordsErrorDescription => 'Сәлден соң қайталап көріңіз.';

  @override
  String get stopWordLanguageKk => 'Қазақша';

  @override
  String get stopWordLanguageRu => 'Орысша';

  @override
  String get stopWordLanguageEn => 'Ағылшынша';

  @override
  String get stopWordSeverityClear => 'Нақты';

  @override
  String get stopWordSeverityAmbiguous => 'Түсініксіз';

  @override
  String get stopWordSeverityClearHint =>
      'Сәйкестік P19 ережесіне сілтеме жасап жариялауды қабылдамайды.';

  @override
  String get stopWordSeverityAmbiguousHint =>
      'Сәйкестік оқиғаны қарауға жібереді.';

  @override
  String stopWordDateBy(String date, String name) {
    return '$date, $name';
  }

  @override
  String get stopWordTermLabel => 'Термин';

  @override
  String get stopWordTermHelper => '1-ден 100-ге дейін таңба.';

  @override
  String get stopWordTermError =>
      '1-ден 100-ге дейінгі таңбадан тұратын термин жазыңыз.';

  @override
  String get stopWordLanguageLabel => 'Тіл';

  @override
  String get stopWordSeverityLabel => 'Қатаңдық';

  @override
  String get stopWordAddTitle => 'Тыйым сөз қосу';

  @override
  String get stopWordAddDescription =>
      'Нақты сәйкестік P19 ережесіне сілтеме жасап жариялауды қабылдамайды. Түсініксіз сәйкестік оқиғаны қарауға жібереді. Өзгеріс сіздің атыңызбен сақталады.';

  @override
  String get stopWordAddSubmit => 'Қосу';

  @override
  String get stopWordAdded => 'Тыйым сөз қосылды.';

  @override
  String get stopWordEdit => 'Өзгерту';

  @override
  String stopWordEditSemantics(String term) {
    return '$term терминін өзгерту';
  }

  @override
  String get stopWordEditTitle => 'Тыйым сөзді өзгерту';

  @override
  String get stopWordEditDescription =>
      'Терминді немесе оның қатаңдығын өзгертіңіз, мысалы, рұқсат етілген мәтін сәйкес келіп қалса. Тіл өзгеріссіз қалады. Өзгеріс сіздің атыңызбен сақталады.';

  @override
  String get stopWordEditSubmit => 'Сақтау';

  @override
  String get stopWordEditUnchanged =>
      'Алдымен терминді немесе қатаңдықты өзгертіңіз.';

  @override
  String get stopWordSaved => 'Тыйым сөз сақталды.';

  @override
  String get stopWordReasonOptionalLabel => 'Себебі (міндетті емес)';

  @override
  String get stopWordReasonOptionalHelper =>
      'Неге өзгертетініңіз. 5-тен 1000-ға дейін таңба.';

  @override
  String get stopWordReasonOptionalError =>
      '5-тен 1000-ға дейінгі таңбадан тұратын себеп жазыңыз немесе бос қалдырыңыз.';

  @override
  String get stopWordRemove => 'Жою';

  @override
  String stopWordRemoveSemantics(String term) {
    return '$term терминін жою';
  }

  @override
  String get stopWordRemoveTitle => 'Іріктеуден алып тастау';

  @override
  String stopWordRemoveDescription(String term) {
    return '«$term» термині іріктеуде қолданылмайды. Жою сіздің себебіңізбен сақталады, оны өзгертуге немесе өшіруге болмайды.';
  }

  @override
  String get stopWordRemoveSubmit => 'Жою';

  @override
  String get stopWordReasonLabel => 'Себебі';

  @override
  String get stopWordReasonHelper =>
      'Терминді неге жоятыныңыз. 5-тен 1000-ға дейін таңба.';

  @override
  String get stopWordReasonError =>
      '5-тен 1000-ға дейінгі таңбадан тұратын себеп жазыңыз.';

  @override
  String get stopWordRemoved => 'Термин жойылды.';

  @override
  String get stopWordErrorTitle => 'Өзгеріс сақталмады';

  @override
  String get stopWordError => 'Сәлден соң қайталап көріңіз.';

  @override
  String get stopWordErrorForbidden =>
      'Сіздің рөліңіз тыйым сөздерді өзгерте алмайды.';

  @override
  String get stopWordErrorDuplicate =>
      'Бұл термин осы тілге арналған тізімде бар.';

  @override
  String get stopWordErrorNotFound => 'Бұл термин табылмады. Тізім жаңартылды.';

  @override
  String get stopWordErrorArchived =>
      'Бұл термин бұрын жойылған. Тізім жаңартылды.';

  @override
  String get webPushPromptTitle => 'Мерзім туралы хабарландырулар браузерде';

  @override
  String get webPushPromptDescription =>
      'Өтініштің заңды мерзімінің 80 %-ы өткенде Kezin сізге хат және браузер хабарландыруын жібереді, бұл бет алдыңғы қатарда болмаса да. Одан кейін браузер рұқсат сұрайды.';

  @override
  String get webPushAllow => 'Хабарландыруға рұқсат беру';

  @override
  String get webPushNotNow => 'Қазір емес';

  @override
  String get webPushOffTitle => 'Браузер хабарландырулары өшірулі';

  @override
  String get webPushOffUnsupported =>
      'Бұл браузер push-хабарландыруларды көрсете алмайды. Төмендегі хабарландырулар мен бүйір мәзірдегі санауыш жұмыс істейді, ал мерзімнің 80 %-ы туралы хабар поштаға да жіберіледі.';

  @override
  String get webPushOffDenied =>
      'Бұл сайт үшін хабарландырулар бұғатталған. Қосу үшін браузердегі сайт параметрлерін (мекенжай жанындағы белгіше) ашып, осы сайтқа хабарландыруға рұқсат беріңіз де, бетті жаңартыңыз.';

  @override
  String get webPushOffDismissed =>
      'Бұл бет фонда тұрғанда өтініштің мерзімі 80 %-ға жеткені туралы хабар алу үшін оларды қосыңыз.';

  @override
  String get webPushOffFailed =>
      'Хабарландыруға рұқсат берілген, бірақ бұл браузерді тіркеу мүмкін болмады. Төмендегі хабарландырулар мен санауыш жұмыс істейді.';

  @override
  String get webPushTryAgain => 'Қайталау';

  @override
  String get userActionCaseDescription =>
      'Модерация шарасын қолдану үшін қызметкер пайдаланушы профилінен ашты.';

  @override
  String get moderationErrorDateTimeRequired => 'Күні мен уақытын көрсетіңіз.';

  @override
  String get caseDeadlineWasDue => 'Мерзімі болған';

  @override
  String get caseReporterNone => 'Шағымданушы жоқ';

  @override
  String get caseReporterStaff => 'Қызметкер';

  @override
  String get caseSectionStaffReport => 'Қызметкер анықтаған';

  @override
  String get caseFactRegisteredBy => 'Тіркеген';

  @override
  String get inviteFilePreviewCaseNumber => '[шағымданушының өтініш нөмірі]';

  @override
  String get moderationBackToQueue => 'Кезекке оралу';

  @override
  String get queueCaseSearchHint => 'Өтініш нөмірі, мысалы KZ-2026-000002';

  @override
  String get queueCaseSearchSubmit => 'Өтінішті ашу';

  @override
  String get queueCaseNotFound => 'Мұндай нөмірлі өтініш жоқ.';

  @override
  String get caseAppealFactAction => 'Шағымданған шара';

  @override
  String get caseAppealFactRule => 'Ереже';

  @override
  String get caseAppealFactReason => 'Себебі';

  @override
  String get caseAppealFactActionDate => 'Қолданылған';

  @override
  String get caseAppealActionError =>
      'Шағымданған шешімді жүктеу мүмкін болмады';

  @override
  String get caseAppealActionLoading => 'Шағымданған шешім жүктелуде';

  @override
  String userActionNotApplied(String reason) {
    return 'Өтініш тіркелді, бірақ шара қолданылмады. $reason';
  }

  @override
  String caseReplyTextNumberHelper(String placeholder) {
    return '$placeholder орнына әр өтініш беруші өз өтінішінің нөмірін алады.';
  }

  @override
  String get caseEventReasonPostReviewFlagged =>
      'Автоматты түрде жарияланды, қарап шығу керек';

  @override
  String get caseEventReasonStopWordMatch => 'Тыйым салынған сөзге сәйкестік';

  @override
  String get caseDeadlineClosed => 'Мерзімі';

  @override
  String inviteFileDocumentTitle(String id) {
    return 'Шақыру файлы $id';
  }
}
