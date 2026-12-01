// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminUsersLocalizationsKk extends AdminUsersLocalizations {
  AdminUsersLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get usersTitle => 'Пайдаланушылар';

  @override
  String get usersRefresh => 'Жаңарту';

  @override
  String get usersSearchHint =>
      'Телефон, атау, пайдаланушы ID немесе іс-шара ID';

  @override
  String get usersSearch => 'Іздеу';

  @override
  String get usersSearchHelp =>
      'Телефон бойынша іздеу қолжетімділік журналында жасырылған нөмірмен жазылады.';

  @override
  String get usersSearchByLabel => 'Іздеу тәсілі';

  @override
  String get usersSearchByAuto => 'Автоматты';

  @override
  String get usersSearchByPhone => 'Телефон';

  @override
  String get usersSearchByDisplayName => 'Атауы';

  @override
  String get usersSearchByUserId => 'Пайдаланушы ID';

  @override
  String get usersSearchByEventId => 'Іс-шара ID';

  @override
  String get usersFilters => 'Сүзгілер';

  @override
  String usersFiltersWithCount(int count) {
    return 'Сүзгілер ($count)';
  }

  @override
  String get usersFiltersSubtitle => 'Пайдаланушылар тізімін тарылту';

  @override
  String get usersFiltersReset => 'Тазарту';

  @override
  String get usersFiltersApply => 'Қолдану';

  @override
  String get usersFilterStatus => 'Пайдаланушы мәртебесі';

  @override
  String get usersFilterStatusAll => 'Барлық мәртебе';

  @override
  String get usersFilterStatusActive => 'Белсенді';

  @override
  String get usersFilterStatusBlocked => 'Бұғатталған';

  @override
  String get usersColumnName => 'Атауы';

  @override
  String get usersColumnPhone => 'Телефон';

  @override
  String get usersColumnStatus => 'Мәртебе';

  @override
  String get usersColumnRegistered => 'Тіркелген уақыты';

  @override
  String get usersErasedName => 'Жойылған аккаунт';

  @override
  String get usersNoPhone => 'Телефон жоқ';

  @override
  String usersPhoneMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get usersStatusActive => 'Белсенді';

  @override
  String get usersStatusSuspended => 'Тоқтатылған';

  @override
  String get usersStatusBanned => 'Бұғатталған';

  @override
  String get usersStatusDeletionRequested => 'Жою сұралған';

  @override
  String get usersStatusDeleted => 'Жойылған';

  @override
  String get usersEmptyTitle => 'Пайдаланушы табылмады';

  @override
  String get usersEmptyDescription => 'Әзірге аккаунттар жоқ.';

  @override
  String get usersEmptyFilteredDescription =>
      'Бұл іздеу немесе сүзгі бойынша ештеңе табылмады. Мәтін мен іздеу түрін қараңыз.';

  @override
  String get usersErrorTitle => 'Пайдаланушыларды жүктеу мүмкін болмады';

  @override
  String get usersErrorDescription => 'Біраздан кейін қайталап көріңіз.';

  @override
  String get usersOfflineTitle => 'Байланыс жоқ';

  @override
  String get usersOfflineDescription => 'Байланысты тексеріп, қайта көріңіз.';

  @override
  String get usersSearchRefusedTitle => 'Бұл іздеуді орындау мүмкін емес';

  @override
  String get usersErrorSearchInvalid =>
      'Мәтін іздеу түріне сәйкес келмейді: телефон ел кодымен жазылады (+7…), ID — UUID, мәтін ұзындығы 100 таңбаға дейін.';

  @override
  String get usersRetry => 'Қайталау';

  @override
  String get usersOpenUnavailable => 'Профиль әзірге қолжетімсіз.';

  @override
  String usersPagination(int page, int total) {
    return '$page / $total бет';
  }

  @override
  String get profileTitle => 'Пайдаланушы профилі';

  @override
  String get profileBack => 'Артқа';

  @override
  String get profileRefresh => 'Жаңарту';

  @override
  String get profileApplyAction => 'Шара қолдану';

  @override
  String get profileApplyActionSemantics =>
      'Осы пайдаланушыға модерация шарасын қолдану';

  @override
  String get profileActionUnavailable => 'Шараны қолдану әзірге қолжетімсіз.';

  @override
  String get profileReasonTitle => 'Бұл профильді не үшін ашасыз?';

  @override
  String get profileReasonDescription =>
      'Себеп қолжетімділік журналына атыңызбен және уақытымен жазылады.';

  @override
  String get profileReasonCaseReview => 'Өтінішті қарау';

  @override
  String get profileReasonDataSubjectRequest => 'Деректер субъектісінің сұрауы';

  @override
  String get profileReasonAuthorityRequest => 'Мемлекеттік органның сұрауы';

  @override
  String get profileReasonUserSupport => 'Пайдаланушыға қолдау';

  @override
  String get profileReasonLegalHoldReview => 'Құқықтық ұстауды қарау';

  @override
  String get profileReasonOpen => 'Профильді ашу';

  @override
  String get profileLoading => 'Профиль жүктелуде';

  @override
  String get profileNotFoundTitle => 'Пайдаланушы табылмады';

  @override
  String get profileNotFoundDescription => 'Мұндай аккаунт жоқ.';

  @override
  String get profileCaseLinkInvalidTitle =>
      'Бұл өтініш пайдаланушыға қатысты емес';

  @override
  String get profileCaseLinkInvalidDescription =>
      'Профильді шағымданушының немесе шағым түскен пайдаланушының өтінішінен ашыңыз.';

  @override
  String get profileErrorTitle => 'Профильді жүктеу мүмкін болмады';

  @override
  String get profileErrorDescription => 'Бір минуттан кейін қайталаңыз.';

  @override
  String get profileOfflineTitle => 'Байланыс жоқ';

  @override
  String get profileOfflineDescription => 'Байланысты тексеріп, қайталаңыз.';

  @override
  String get profileRetry => 'Қайталау';

  @override
  String get profileLevelFull =>
      'Рөліңіз толық телефонды және келісімдерді көреді.';

  @override
  String get profileLevelCaseLinked =>
      'Рөліңіз өтініштегі пайдаланушының жасырын телефонын және келісімдерін көреді.';

  @override
  String get profileLevelBasic =>
      'Рөліңіз жасырын телефонды көреді, келісімдерді көрмейді.';

  @override
  String get profileSectionDetails => 'Мәліметтер';

  @override
  String get profileFactStatus => 'Күйі';

  @override
  String get profileFactStatusUntil => 'Күй мерзімі';

  @override
  String get profileFactStatusReason => 'Себебі';

  @override
  String get profileFactPhone => 'Телефон';

  @override
  String get profileFactPhoneState => 'Телефонды растау';

  @override
  String get profilePhoneConfirmed => 'Расталған';

  @override
  String get profilePhoneNotConfirmed => 'Расталмаған';

  @override
  String get profileFactSignIn => 'Кіру тәсілдері';

  @override
  String get profileSignInSms => 'SMS';

  @override
  String get profileSignInApple => 'Apple';

  @override
  String get profileSignInGoogle => 'Google';

  @override
  String get profileFactRegistered => 'Тіркелген';

  @override
  String get profileFactCommercial => '«Коммерциялық» белгісі';

  @override
  String get profileFactDeletionDue => 'Жойылу күні';

  @override
  String get profileYes => 'Иә';

  @override
  String get profileNo => 'Жоқ';

  @override
  String get profileSectionConsents => 'Келісімдер';

  @override
  String get profileConsentC1 => 'C1 · Жеке деректер';

  @override
  String get profileConsentC2 => 'C2 · Геолокация';

  @override
  String get profileConsentC5 => 'C5 · Маркетинг';

  @override
  String get profileConsentGiven => 'Берілген';

  @override
  String get profileConsentWithdrawn => 'Қайтарылған';

  @override
  String profileConsentLine(String state, String time, String versions) {
    return '$state · $time · нұсқа $versions';
  }

  @override
  String get profileSectionHolds => 'Құқықтық ұстаулар';

  @override
  String get profileNoHolds => 'Құқықтық ұстаулар жоқ.';

  @override
  String profileHoldLine(String reason, String time, String by) {
    return '$reason · $time салынды, $by';
  }

  @override
  String profileHoldReleased(String time) {
    return '$time алынды';
  }

  @override
  String get profileHoldActive => 'Күшінде';

  @override
  String get profileSectionStats => 'Бедел және сенімділік';

  @override
  String get profileStatCreated => 'Құрылған іс-шаралар';

  @override
  String get profileStatHeld => 'Өткізілген іс-шаралар';

  @override
  String get profileStatAttended => 'Қатысқан іс-шаралар';

  @override
  String get profileStatCancellations => '90 күндегі бас тартулар';

  @override
  String get profileStatAttendance => 'Қатысу';

  @override
  String get profileStatReliability => 'Сенімділік';

  @override
  String get profileStatNoData => 'Деректер жеткіліксіз';

  @override
  String profileStatPercent(int value) {
    return '$value %';
  }

  @override
  String profileStatReliabilityRestricted(int value) {
    return '$value %, сенімділік бойынша шектелген';
  }

  @override
  String get profileTabBlocks => 'Блоктаулар';

  @override
  String get profileTabReports => 'Шағымдар';

  @override
  String get profileTabHistory => 'Модерация тарихы';

  @override
  String get profileTabOrganized => 'Ұйымдастырған іс-шаралар';

  @override
  String get profileTabJoined => 'Қатысқан іс-шаралар';

  @override
  String get profileTabsLabel => 'Профиль тізімдері';

  @override
  String get profileDirectionBy => 'Осы пайдаланушыдан';

  @override
  String get profileDirectionAgainst => 'Осы пайдаланушыға';

  @override
  String get profileColumnItem => 'Нысан';

  @override
  String get profileColumnDetails => 'Толығырақ';

  @override
  String get profileColumnStatus => 'Күйі';

  @override
  String get profileColumnDate => 'Күні';

  @override
  String get profileTabEmptyTitle => 'Мұнда ештеңе жоқ';

  @override
  String get profileTabEmptyDescription =>
      'Бұл тізімде пайдаланушы бойынша жазба жоқ.';

  @override
  String get profileTabErrorTitle => 'Тізімді жүктеу мүмкін болмады';

  @override
  String get profileTabErrorDescription => 'Бір минуттан кейін қайталаңыз.';

  @override
  String get profileTabForbiddenTitle => 'Рөліңіз үшін қолжетімсіз';

  @override
  String get profileTabForbiddenDescription =>
      'Рөлі кеңірек әріптесіңізге жүгініңіз.';

  @override
  String get profileValueReceived => 'Алынды';

  @override
  String get profileValueTriaged => 'Бағаланды';

  @override
  String get profileValueDecided => 'Шешім қабылданды';

  @override
  String get profileValueAnswered => 'Жауап берілді';

  @override
  String get profileValueAppealed => 'Дау айтылды';

  @override
  String get profileValueClosed => 'Жабылды';

  @override
  String get profileValueActive => 'Күшінде';

  @override
  String get profileValueScheduled => 'Жоспарланған';

  @override
  String get profileValueEnded => 'Аяқталды';

  @override
  String get profileValueReverted => 'Қайтарылды';

  @override
  String get profileValueDraft => 'Жоба';

  @override
  String get profileValueUnderReview => 'Қарауда';

  @override
  String get profileValuePublished => 'Жарияланған';

  @override
  String get profileValueHidden => 'Жасырылған';

  @override
  String get profileValueCancelled => 'Бас тартылды';

  @override
  String get profileValueCompleted => 'Аяқталды';

  @override
  String get profileValueGoing => 'Барады';

  @override
  String get profileValuePending => 'Күтуде';

  @override
  String get profileValueDeclined => 'Қабылданбады';

  @override
  String get profileValueExpired => 'Мерзімі өтті';

  @override
  String get profileValueLeft => 'Шықты';

  @override
  String get profileValueWaiting => 'Күту тізімі';

  @override
  String get profileValuePromoted => 'Қатысушыға ауыстырылды';

  @override
  String get profileValueWarn => 'Ескерту';

  @override
  String get profileValueRestrict => 'Шектеу';

  @override
  String get profileValueSuspend => 'Тоқтата тұру';

  @override
  String get profileValueBan => 'Бұғаттау';

  @override
  String get profileValueRestore => 'Қалпына келтіру';

  @override
  String get profileValueHideContent => 'Контент жасырылды';

  @override
  String get profileValueRemoveContent => 'Контент жойылды';

  @override
  String get profileValueHideProfilePhoto => 'Профиль фотосы жасырылды';

  @override
  String get profileValueUnpublishEvent => 'Іс-шара жарияланымнан алынды';

  @override
  String get profileValueCancelEvent => 'Іс-шара тоқтатылды';

  @override
  String get profileValueApproveEvent => 'Іс-шара мақұлданды';

  @override
  String get profileValueDeclineEvent => 'Іс-шара қабылданбады';

  @override
  String get profileValueLiftAutomatedDecision => 'Автоматты шешім алынды';
}
