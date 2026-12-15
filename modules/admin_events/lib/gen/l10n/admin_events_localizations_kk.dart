// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminEventsLocalizationsKk extends AdminEventsLocalizations {
  AdminEventsLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get eventsTitle => 'Іс-шаралар';

  @override
  String get eventsDescription =>
      'Кез келген жария немесе жеке іс-шараны табыңыз.';

  @override
  String get eventsTableLabel => 'Іс-шаралар';

  @override
  String get eventsSearchLabel =>
      'Іс-шараларды идентификатор немесе атау бойынша іздеу';

  @override
  String get eventsSearchPlaceholder => 'Идентификатор немесе атау';

  @override
  String get eventsRefresh => 'Жаңарту';

  @override
  String get eventsRetry => 'Қайталау';

  @override
  String get eventsFilters => 'Сүзгілер';

  @override
  String eventsFiltersWithCount(int count) {
    return 'Сүзгілер ($count)';
  }

  @override
  String get eventsFiltersSubtitle => 'Тізімді тарылту';

  @override
  String get eventsFiltersReset => 'Тастау';

  @override
  String get eventsFiltersApply => 'Қолдану';

  @override
  String get eventsFilterCancel => 'Бас тарту';

  @override
  String get eventsFilterAll => 'Барлығы';

  @override
  String get eventsFilterState => 'Күйі';

  @override
  String get eventsFilterKind => 'Түрі';

  @override
  String get eventsFilterPostReviewFlagged =>
      'Жарияланғаннан кейін белгіленген';

  @override
  String get eventsFilterOrganizer => 'Ұйымдастырушы идентификаторы';

  @override
  String get eventsFilterOrganizerHelper =>
      'Профильдегі пайдаланушы идентификаторы.';

  @override
  String get eventsFilterStartRange => 'Басталуы аралығы';

  @override
  String get eventsColumnTitle => 'Атауы';

  @override
  String get eventsColumnOrganizer => 'Ұйымдастырушы';

  @override
  String get eventsColumnStart => 'Басталуы';

  @override
  String get eventsColumnCreated => 'Құрылған';

  @override
  String get eventsColumnReviewDue => 'Тексеру мерзімі';

  @override
  String get eventsColumnState => 'Күйі';

  @override
  String get eventsColumnFlags => 'Тексеру белгілері';

  @override
  String get eventsFlagAlwaysReview => 'Әрдайым тексеріледі';

  @override
  String get eventsFlagPostReview => 'Жарияланғаннан кейін белгіленген';

  @override
  String get eventsEmptyValue => '-';

  @override
  String get eventsDeletedUser => 'Жойылған пайдаланушы';

  @override
  String get eventsEmptyTitle => 'Іс-шаралар жоқ';

  @override
  String get eventsEmptyDescription => 'Әзірге іс-шаралар жоқ.';

  @override
  String get eventsEmptyFilteredDescription =>
      'Іздеу мен сүзгілерге сәйкес іс-шара жоқ.';

  @override
  String get eventsErrorTitle => 'Іс-шаралар жүктелмеді';

  @override
  String get eventsErrorDescription => 'Сәлден кейін қайталап көріңіз.';

  @override
  String get eventsOfflineTitle => 'Байланыс жоқ';

  @override
  String get eventsOfflineDescription => 'Байланысты тексеріп, қайталаңыз.';

  @override
  String get eventsError => 'Іс-шараларды жүктеу мүмкін болмады.';

  @override
  String get eventsErrorInvalid => 'Іздеу немесе сүзгілер дұрыс емес.';

  @override
  String get eventsErrorForbidden => 'Рөліңіз үшін қолжетімді емес.';

  @override
  String eventsPagination(int page, int pages) {
    return '$page-бет, барлығы $pages';
  }

  @override
  String get eventKindPublic => 'Жария';

  @override
  String get eventKindPrivate => 'Жеке';

  @override
  String get eventStateDraft => 'Жоба';

  @override
  String get eventStateUnderReview => 'Тексеруде';

  @override
  String get eventStatePublished => 'Жарияланған';

  @override
  String get eventStateHidden => 'Жасырылған';

  @override
  String get eventStateCancelled => 'Бас тартылған';

  @override
  String get eventStateCompleted => 'Аяқталған';

  @override
  String get eventReviewReasonPilot => 'Пилоттық кезең';

  @override
  String get eventReviewReasonTwoPerson => 'Екі адамдық іс-шара';

  @override
  String get eventReviewReasonGenderRestricted => 'Жынысы бойынша шектеу';

  @override
  String get eventReviewReasonStopWordAmbiguous => 'Тыйым сөз, анық емес';

  @override
  String get eventReviewReasonStopWordAutoHidden =>
      'Тыйым сөз, автоматты түрде жасырылды';

  @override
  String get eventJoinOpen => 'Еркін қосылу';

  @override
  String get eventJoinApproval => 'Растаумен';

  @override
  String get eventLanguageRu => 'Орыс тілі';

  @override
  String get eventLanguageKk => 'Қазақ тілі';

  @override
  String get eventLanguageEn => 'Ағылшын тілі';

  @override
  String get eventLanguageOther => 'Басқа';

  @override
  String get eventGenderFemale => 'Әйелдер';

  @override
  String get eventGenderMale => 'Ер адамдар';

  @override
  String get eventActorOrganizer => 'Ұйымдастырушы';

  @override
  String get eventActorModerator => 'Модератор';

  @override
  String get eventActorSystem => 'Жүйе';

  @override
  String get eventRecordingPending => 'Әлі белгіленбеген';

  @override
  String get eventRecordingRecorded => 'Белгіленген';

  @override
  String get eventRecordingNotRecorded => 'Белгіленбеген';

  @override
  String get eventYes => 'Иә';

  @override
  String get eventNo => 'Жоқ';

  @override
  String get eventLoading => 'Іс-шара жүктелуде';

  @override
  String get eventRefresh => 'Жаңарту';

  @override
  String get eventBack => 'Артқа';

  @override
  String get eventNotFoundTitle => 'Іс-шара табылмады';

  @override
  String get eventNotFoundDescription =>
      'Ол жойылған болуы мүмкін немесе идентификатор қате.';

  @override
  String get eventSectionOverview => 'Іс-шара';

  @override
  String get eventSectionReview => 'Тексеру бағыты';

  @override
  String get eventSectionStatus => 'Қайтару, жасыру және бас тарту';

  @override
  String get eventSectionContent => 'Сипаттама мен фотолар';

  @override
  String get eventSectionHistory => 'Күйлер тарихы';

  @override
  String get eventSectionChanges => 'Өзгерістер';

  @override
  String eventIdValue(String id) {
    return 'Іс-шара идентификаторы: $id';
  }

  @override
  String get eventFactOrganizer => 'Ұйымдастырушы';

  @override
  String get eventFactCategory => 'Санат';

  @override
  String get eventFactLanguages => 'Тілдер';

  @override
  String get eventFactWhen => 'Қашан';

  @override
  String get eventFactCity => 'Қала және аудан';

  @override
  String get eventFactAddress => 'Мекенжай';

  @override
  String get eventFactPrivateAddress =>
      'Мекенжай (тек қызметкерлерге көрінеді)';

  @override
  String get eventFactMeetingPoint => 'Кездесу орны';

  @override
  String get eventFactCapacity => 'Орын саны';

  @override
  String get eventFactJoinPolicy => 'Қосылу';

  @override
  String get eventFactCounts => 'Қатысушылар';

  @override
  String eventCountsValue(int going, int confirmed, int waitlist, int pending) {
    return 'Барады: $going, расталған: $confirmed, күту тізімінде: $waitlist, күтуде: $pending';
  }

  @override
  String get eventFactRecording => 'Қатысуды белгілеу';

  @override
  String get eventFactCreated => 'Құрылған';

  @override
  String get eventFactFirstPublished => 'Алғаш жарияланған';

  @override
  String get eventFactRestriction => 'Жас пен жыныс бойынша шектеу';

  @override
  String eventRestrictionAgeRange(int min, int max) {
    return 'Жасы: $min–$max';
  }

  @override
  String eventRestrictionAgeFrom(int min) {
    return 'Ең кіші жасы: $min';
  }

  @override
  String eventRestrictionAgeTo(int max) {
    return 'Ең үлкен жасы: $max';
  }

  @override
  String eventRestrictionGender(String gender) {
    return 'жынысы: $gender';
  }

  @override
  String eventRestrictionReason(String reason) {
    return 'негіздеме: $reason';
  }

  @override
  String eventRangeSameDay(String date, String from, String to) {
    return '$date, $from - $to';
  }

  @override
  String get eventOpenOrganizer => 'Ұйымдастырушы профилін ашу';

  @override
  String get eventReviewReasons => 'Тексеру себептері';

  @override
  String get eventReviewAlways => 'Әрдайым тексеріледі';

  @override
  String get eventReviewRequested => 'Тексеру сұралды';

  @override
  String get eventReviewTarget => 'Мақсатты мерзім';

  @override
  String get eventReviewMaximum => 'Шекті мерзім';

  @override
  String get eventReviewPostFlag => 'Жарияланғаннан кейін белгіленген';

  @override
  String get eventReviewRound => 'Тексеру кезеңі';

  @override
  String get eventOpenReviewCase => 'Тексеру өтінішін ашу';

  @override
  String get eventReturnReason => 'Қайтару себебі';

  @override
  String get eventHiddenReason => 'Жасыру себебі';

  @override
  String get eventRemovedAt => 'Жойылған';

  @override
  String get eventUnpublishedByAccount =>
      'Аккаунт мәртебесіне байланысты жарияланымнан алынған';

  @override
  String get eventCancelledBy => 'Бас тартқан';

  @override
  String get eventCancelledAt => 'Бас тартылған';

  @override
  String get eventCancelReason => 'Бас тарту себебі';

  @override
  String get eventCancelCounted => 'Беделде ескерілген';

  @override
  String get eventHistoryEmpty => 'Әзірге қадамдар жоқ.';

  @override
  String eventHistoryFrom(String state) {
    return 'Күйден: $state';
  }

  @override
  String get eventChangesEmpty => 'Іс-шара жарияланғаннан кейін өңделмеген.';

  @override
  String get eventChangeEdited => 'Өзгертілді';

  @override
  String get eventChangeWithinTwoHours => 'Басталуына екі сағаттан аз қалғанда';

  @override
  String get eventChangeCountedAsCancellation => 'Бас тарту ретінде ескерілген';

  @override
  String get eventOpenCase => 'Өтінішті ашу';

  @override
  String get eventTabsLabel => 'Іс-шара бөлімдері';

  @override
  String get eventTabDetails => 'Мәліметтер';

  @override
  String get eventTabAttendance => 'Қатысу';

  @override
  String get attendanceLoading => 'Қатысу жүктелуде';

  @override
  String get attendanceErrorTitle => 'Қатысу жүктелмеді';

  @override
  String get attendanceUnavailableTitle => 'Қатысу қолжетімсіз';

  @override
  String get attendanceUnavailableDescription =>
      'Бас тартылған немесе жарияланбаған кездесуде қатысу жоқ.';

  @override
  String attendanceInsideWindowTitle(String time) {
    return '$time дейін тек оқуға';
  }

  @override
  String get attendanceInsideWindowMessage =>
      'Ұйымдастырушы кездесу аяқталғаннан кейін 24 сағатқа дейін белгілерді қосымшада түзетеді. Содан кейін оларды қызметкерлер түзете алады.';

  @override
  String get attendanceRoleReadOnlyTitle => 'Рөліңіз қатысуды тек оқи алады';

  @override
  String get attendanceRoleReadOnlyMessage =>
      'Белгілерді модераторлар мен әкімшілер түзетеді.';

  @override
  String get attendanceFactWindow => 'Ұйымдастырушы терезесі жабылады';

  @override
  String get attendanceFactRecords => 'Қатысушылар белгілері';

  @override
  String get attendanceFactConfirmations => 'Растаулар';

  @override
  String get attendanceTableLabel => 'Кездесудің қатысуы';

  @override
  String get attendanceColumnPerson => 'Адам';

  @override
  String get attendanceColumnRecord => 'Белгі';

  @override
  String get attendanceColumnMethods => 'Тәсілдер';

  @override
  String get attendanceColumnCreatedBy => 'Кім белгіледі';

  @override
  String get attendanceColumnCorrections => 'Түзетулер';

  @override
  String get attendanceNoCorrections => 'Түзетулер жоқ';

  @override
  String get attendanceEmptyTitle => 'Қатысушылар жоқ';

  @override
  String get attendanceEmptyDescription => 'Бұл кездесуге ешкім қосылмаған.';

  @override
  String get attendanceRecorded => 'Белгіленген';

  @override
  String get attendanceNoRecord => 'Белгі жоқ';

  @override
  String get attendanceMethodQr => 'QR-код';

  @override
  String get attendanceMethodCheckoff => 'Ұйымдастырушы белгісі';

  @override
  String get attendanceMethodModerator => 'Модератор';

  @override
  String get attendanceMethodAuthor => 'Автор';

  @override
  String get attendanceActorParticipant => 'Қатысушы';

  @override
  String attendanceActor(String name, String role) {
    return '$name ($role)';
  }

  @override
  String attendanceOrganizerRow(String name) {
    return '$name (ұйымдастырушы)';
  }

  @override
  String get attendanceAuthorLocked => 'Автоматты белгі, тек оқуға';

  @override
  String get attendanceCorrectionAdded => 'Қосылды';

  @override
  String get attendanceCorrectionRemoved => 'Жойылды';

  @override
  String get attendanceCorrectionFromCase => 'Дау өтініші бойынша';

  @override
  String get attendanceColumnActions => 'Әрекеттер';

  @override
  String get attendanceAdd => 'Белгі қосу';

  @override
  String get attendanceRemove => 'Белгіні жою';

  @override
  String attendanceAddSemantics(String name) {
    return '$name үшін қатысу белгісін қосу';
  }

  @override
  String attendanceRemoveSemantics(String name) {
    return '$name қатысу белгісін жою';
  }

  @override
  String get attendanceCancel => 'Бас тарту';

  @override
  String attendanceAddTitle(String name) {
    return '$name үшін белгі қосу';
  }

  @override
  String attendanceRemoveTitle(String name) {
    return '$name белгісін жою';
  }

  @override
  String get attendanceAddDescription =>
      'Белгі «модератор» тәсілімен қосылады. Сенімділікті, қатысу пайызын және метрикаларды сервер қайта есептейді. Түзету журналға жазылады, оны өзгертуге немесе жоюға болмайды.';

  @override
  String get attendanceRemoveDescription =>
      'Белгі жойылады. Сенімділікті, қатысу пайызын және метрикаларды сервер қайта есептейді. Түзету журналға жазылады, оны өзгертуге немесе жоюға болмайды.';

  @override
  String get attendanceReasonLabel => 'Себебі';

  @override
  String get attendanceReasonHelper =>
      'Белгі неге өзгеретінін жазыңыз, 5-тен 500 таңбаға дейін.';

  @override
  String get attendanceCorrectionReasonError =>
      'Себепті 5-тен 500 таңбаға дейін жазыңыз.';

  @override
  String get attendanceLinkedToCase => 'Түзету дау өтінішіне байланады.';

  @override
  String get attendanceCorrectionErrorTitle => 'Белгі өзгертілмеді';

  @override
  String get attendanceCorrectionError =>
      'Түзетуді сақтау мүмкін болмады. Сәлден кейін қайталап көріңіз.';

  @override
  String get attendanceErrorNotParticipant =>
      'Бұл адам кездесу қатысушысы болмаған, сондықтан оған белгі қою мүмкін емес.';

  @override
  String get attendanceErrorAuthorLocked =>
      'Ұйымдастырушының автоматты белгісін өзгертуге болмайды.';

  @override
  String get attendanceErrorAlreadyExists =>
      'Бұл адамда белгі бар. Қойынды жаңартылды.';

  @override
  String get attendanceErrorRecordNotFound =>
      'Бұл адамда жоятын белгі жоқ. Қойынды жаңартылды.';

  @override
  String get attendanceErrorWindowOpen =>
      'Ұйымдастырушы белгілерді әлі қосымшада түзете алады. Қойынды жаңартылды.';

  @override
  String get attendanceErrorCaseLinkInvalid =>
      'Дау өтініші бұл кездесуге қатысты емес.';

  @override
  String get attendanceAddedSnackbar => 'Белгі қосылды.';

  @override
  String get attendanceRemovedSnackbar => 'Белгі жойылды.';

  @override
  String get attendanceFromCaseTitle => 'Дау өтінішінен ашылды';

  @override
  String get attendanceFromCaseMessage =>
      'Түзетулер өтінішке байланады. Шағым авторына мерзімінде жауап беру үшін оған оралыңыз.';

  @override
  String get attendanceReturnToCase => 'Өтінішке оралу';

  @override
  String get eventCancelCodeWeatherOrForceMajeure =>
      'Ауа райы немесе форс-мажор';

  @override
  String get eventCancelCodeNotEnoughParticipants => 'Қатысушылар жеткіліксіз';

  @override
  String get eventCancelCodeOrganizerCannotAttend =>
      'Ұйымдастырушы келе алмайды';

  @override
  String get eventCancelCodeVenueUnavailable => 'Өтетін орын қолжетімсіз';

  @override
  String get eventCancelCodeOther => 'Басқа';

  @override
  String get eventCancelCodeAccountDeleted => 'Аккаунт жойылды';

  @override
  String get eventCancelCodeModeratorDecision => 'Модератордың шешімі';

  @override
  String get eventCancelReasonText => 'Бас тарту туралы түсініктеме';

  @override
  String eventDocumentTitle(String id) {
    return 'Іс-шара $id';
  }
}
