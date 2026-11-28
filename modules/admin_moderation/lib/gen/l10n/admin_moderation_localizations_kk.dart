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
  String get queueFiltersClose => 'Сүзгілерді жабу';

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
  String get queueColumnKind => 'Түрі';

  @override
  String get queueColumnTarget => 'Нысан';

  @override
  String get queueColumnCategory => 'Санат';

  @override
  String get queueColumnSeverity => 'Маңыздылығы';

  @override
  String get queueColumnStatus => 'Күйі';

  @override
  String get queueColumnReports => 'Шағым';

  @override
  String get queueColumnAssignee => 'Орындаушы';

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
  String get caseActionInterim => 'уақытша';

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
  String get caseFileTitle => 'Шақыру құжаты';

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
  String get caseInterimDialogUnavailable =>
      'Шараны қолдану әзірге мүмкін емес.';

  @override
  String get caseInterimDialogLater => 'Кейін қолдану';
}
