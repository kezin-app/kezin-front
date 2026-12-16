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
  String get usersScreensLabel => 'Пайдаланушылар бөлімінің экрандары';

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
  String get profileBack => 'Артқа';

  @override
  String get profileRefresh => 'Жаңарту';

  @override
  String get profileApplyAction => 'Шара қолдану';

  @override
  String get profileApplyActionSemantics =>
      'Осы пайдаланушыға модерация шарасын қолдану';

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
  String get profileConsentWithdrawn => 'Берілмеген (қайтарылған)';

  @override
  String profileConsentLine(String state, String time) {
    return '$state · $time';
  }

  @override
  String get profileConsentNotGiven => 'Берілмеген';

  @override
  String get profileConsentEarlier => 'Алдыңғы жазбалар';

  @override
  String profileConsentDocument(String name, String version) {
    return '$name · нұсқа $version';
  }

  @override
  String get profileDocumentTermsOfService => 'Пайдаланушы келісімі';

  @override
  String get profileDocumentPrivacyPolicy => 'Құпиялылық саясаты';

  @override
  String get profileDocumentPersonalData => 'Жеке деректерді өңдеуге келісім';

  @override
  String get profileDocumentLocation => 'Геолокацияға келісім';

  @override
  String get profileDocumentMarketing => 'Жарнамалық хабарламаларға келісім';

  @override
  String get profileDocumentCommunityRules => 'Қауымдастық ережелері';

  @override
  String get profileDocumentOrganizerTerms => 'Ұйымдастырушылар шарттары';

  @override
  String get profileDocumentModerationPolicy => 'Модерация саясаты';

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

  @override
  String get dialogCancel => 'Бас тарту';

  @override
  String get reasonLabel => 'Себеп';

  @override
  String reasonHelper(int max) {
    return '5-тен $max таңбаға дейін. Әрекетпен бірге жазылады.';
  }

  @override
  String reasonError(int max) {
    return '5-тен $max таңбаға дейін себеп көрсетіңіз.';
  }

  @override
  String get failTitle => 'Сұрау орындалмады';

  @override
  String get failForbidden => 'Бұл сіздің рөліңізге қолжетімсіз.';

  @override
  String get failOffline => 'Байланыс жоқ. Желіні тексеріп, қайталаңыз.';

  @override
  String get failValidation => 'Енгізілген мәндерді тексеріп, қайталаңыз.';

  @override
  String get failUserNotFound => 'Пайдаланушы табылмады.';

  @override
  String get failGeneric => 'Бірдеңе қате кетті. Қайталап көріңіз.';

  @override
  String get failDsrPhoneMissing =>
      'Аккаунтта телефон нөмірі жоқ, код жіберілмейді. Адам қолданбадағы экспортты немесе жоюды пайдаланады.';

  @override
  String get failDsrAlreadyOpen =>
      'Бұл адамға сұрау әлдеқашан ашық. Алдымен оны аяқтаңыз.';

  @override
  String get failOtpDeliveryFailed =>
      'Кодты жіберу мүмкін болмады. Сәл кейін қайталаңыз.';

  @override
  String get failOtpCodeInvalid =>
      'Код қате. Бес қате кодтан кейін сұрау қабылданбайды.';

  @override
  String get failDsrVerificationExpired =>
      'Кодтың мерзімі өтті немесе сұрау қабылданбады. Оны орындау мүмкін емес; жаңасын тіркеңіз.';

  @override
  String get failDsrInvalidState => 'Сұраудың күйі өзгерді. Тізім жаңартылды.';

  @override
  String get failDsrNotFound => 'Сұрау табылмады.';

  @override
  String get failDsrNotVerified =>
      'Сұрау әлі расталмады. Алдымен кодты енгізіңіз.';

  @override
  String get failDeletionAlreadyRequested =>
      'Бұл аккаунтты жою әлдеқашан жүріп жатыр.';

  @override
  String get profileDataRequests => 'Деректер сұраулары';

  @override
  String get dsrTitle => 'Деректер субъектісінің сұраулары';

  @override
  String get dsrSubtitle =>
      'Қолданбадан тыс алынған экспорт және жою сұраулары';

  @override
  String get dsrCreate => 'Жаңа сұрау';

  @override
  String get dsrCreateSemantics => 'Деректер субъектісінің сұрауын тіркеу';

  @override
  String get dsrColumnType => 'Түрі';

  @override
  String get dsrColumnState => 'Растау';

  @override
  String get dsrColumnReceived => 'Алынды';

  @override
  String get dsrColumnDue => 'Мерзімі';

  @override
  String get dsrColumnJob => 'Тапсырма';

  @override
  String get dsrColumnActions => 'Әрекеттер';

  @override
  String get dsrNoDueDate => 'Басталмаған';

  @override
  String get dsrEmptyTitle => 'Сұраулар жоқ';

  @override
  String get dsrEmptyDescription => 'Бұл адам үшін сұрау тіркелмеген.';

  @override
  String get dsrKeptNote =>
      'Ашық шағымға немесе заңды ұстауға байланысты деректер жою кезінде шектеулі қолжетімділікпен сақталады; жоюлар тізімін қараңыз.';

  @override
  String get dsrKindExport => 'Деректер экспорты';

  @override
  String get dsrKindDeletion => 'Аккаунтты жою';

  @override
  String get dsrKindLabel => 'Сұрау түрі';

  @override
  String get dsrChannelLabel => 'Қалай алынды';

  @override
  String get dsrChannelEmail => 'Эл. пошта';

  @override
  String get dsrChannelLetter => 'Хат';

  @override
  String get dsrChannelPhoneCall => 'Қоңырау';

  @override
  String get dsrChannelOther => 'Басқа';

  @override
  String get dsrNoteLabel => 'Ескертпе (міндетті емес)';

  @override
  String get dsrStatusAwaiting => 'Кодты күтуде';

  @override
  String get dsrStatusVerified => 'Расталды';

  @override
  String get dsrStatusExecuted => 'Орындалды';

  @override
  String get dsrStatusRejected => 'Қабылданбады';

  @override
  String get dsrJobAwaiting =>
      'Код тіркелген нөмірге жіберілді; 30 минут жарамды.';

  @override
  String get dsrJobVerified => 'Орындауға дайын';

  @override
  String get dsrJobRejected => 'Қабылданбады: оны орындау мүмкін емес.';

  @override
  String dsrJobExportStarted(String date) {
    return 'Экспорт басталды (мерзімі $date). JSON файлы қолданбада жеткізіледі.';
  }

  @override
  String dsrJobDeletionStarted(String date) {
    return 'Кіру бұғатталды (жою мерзімі $date). Шағымға немесе ұстауға байланысты деректер сақталады.';
  }

  @override
  String get dsrCreateTitle => 'Деректер субъектісінің сұрауын тіркеу';

  @override
  String get dsrCreateDescription =>
      'Код аккаунттағы нөмірге жіберіледі. Адам оны сізге айтады.';

  @override
  String get dsrCreateSubmit => 'Тіркеу және код жіберу';

  @override
  String get dsrCodeSent => 'Код тіркелген нөмірге жіберілді';

  @override
  String get dsrEnterCode => 'Кодты енгізу';

  @override
  String get dsrVerifyTitle => 'Кодты енгізіңіз';

  @override
  String get dsrVerifyDescription =>
      'Адамнан алты таңбалы кодты сұраңыз. Бес қате кодтан немесе 30 минуттан кейін сұрау біржола қабылданбайды.';

  @override
  String get dsrVerifySubmit => 'Растау';

  @override
  String get dsrCodeLabel => 'Код';

  @override
  String get dsrCodeHelper => 'Алты сан';

  @override
  String get dsrCodeSemantics => 'Адам айтқан алты таңбалы растау коды';

  @override
  String get dsrVerified => 'Сұрау расталды';

  @override
  String get dsrExecuteExport => 'Деректерді экспорттау';

  @override
  String get dsrExecuteDeletion => 'Жоюды орындау';

  @override
  String get dsrExecuteExportTitle => 'Деректерді экспорттау керек пе?';

  @override
  String get dsrExecuteExportDescription =>
      'JSON файлы дайындалып, адамға қолданбада 10 жұмыс күні ішінде жеткізіледі.';

  @override
  String get dsrExecuteDeletionTitle => 'Жоюды орындау керек пе?';

  @override
  String get dsrExecuteDeletionDescription =>
      'Кіру бірден бұғатталады, жою 15 жұмыс күні ішінде аяқталады. Ашық шағымға немесе заңды ұстауға байланысты деректер шектеулі қолжетімділікпен сақталады. Мұны қайтару мүмкін емес.';

  @override
  String get dsrExportStarted => 'Экспорт басталды';

  @override
  String get dsrDeletionStarted => 'Жою басталды: кіру бұғатталды';

  @override
  String get failLegalHoldNotFound => 'Заңды ұстау табылмады.';

  @override
  String get failLegalHoldAlreadyReleased =>
      'Бұл заңды ұстау әлдеқашан алынды.';

  @override
  String get profileHoldPlace => 'Заңды ұстауды орнату';

  @override
  String get profileHoldRelease => 'Алу';

  @override
  String profileHoldReleaseSemantics(String reason) {
    return 'Заңды ұстауды алу: $reason';
  }

  @override
  String get profileHoldPlaceTitle => 'Заңды ұстауды орнату';

  @override
  String get profileHoldPlaceDescription =>
      'Шағым немесе орган сұрауы ашық кезде деректер жойылмайды. Жүріп жатқан жою ішінара ұсталған болып көрінеді.';

  @override
  String get profileHoldPlaceSubmit => 'Орнату';

  @override
  String get profileHoldPlaced => 'Заңды ұстау орнатылды';

  @override
  String get profileHoldReleaseTitle => 'Заңды ұстауды алу';

  @override
  String profileHoldReleaseDescription(String reason) {
    return '«$reason» ұстауы аяқталады. Ішінара ұсталған жою келесі іске қосуда осы аймақты өшіруді жалғастырады.';
  }

  @override
  String get profileHoldReleaseSubmit => 'Ұстауды алу';

  @override
  String get profileHoldReleasedSnack => 'Заңды ұстау алынды';

  @override
  String get usersLinkDeletions => 'Жоюлар';

  @override
  String get deletionTitle => 'Аккаунттарды жою';

  @override
  String get deletionSubtitle => 'Әр жою 15 жұмыс күні мерзіміне қатысты';

  @override
  String get deletionEmptyTitle => 'Жоюлар жоқ';

  @override
  String get deletionEmptyDescription => 'Жою тапсырмалары жоқ.';

  @override
  String get deletionColumnUser => 'Аккаунт';

  @override
  String get deletionColumnStarted => 'Кім бастады';

  @override
  String get deletionColumnStatus => 'Күйі';

  @override
  String get deletionColumnDue => 'Мерзімі';

  @override
  String get deletionColumnHeld => 'Ұсталған аймақтар';

  @override
  String deletionUserRef(String id) {
    return '…$id';
  }

  @override
  String get deletionDueSoon => 'Мерзімі жақын';

  @override
  String get deletionNothingHeld => 'Ештеңе ұсталмаған';

  @override
  String get deletionStatusRequested => 'Сұралды';

  @override
  String get deletionStatusSignInBlocked => 'Кіру бұғатталды';

  @override
  String get deletionStatusCompleted => 'Аяқталды';

  @override
  String get deletionStatusPartiallyHeld => 'Ішінара ұсталған';

  @override
  String get deletionSourceUser => 'Пайдаланушы';

  @override
  String get deletionSourceStaff => 'Қызметкер';

  @override
  String get deletionReasonUserRequest => 'Пайдаланушы сұрауы';

  @override
  String get deletionReasonConsentWithdrawn => 'Келісім қайтарылды';

  @override
  String get deletionReasonDataSubjectRequest =>
      'Деректер субъектісінің сұрауы';

  @override
  String get deletionReasonUnderAge => 'Кәмелетке толмаған';

  @override
  String get profileSectionCommercial => '«Коммерциялық» белгісі';

  @override
  String get profileCommercialNotSet => 'Белгі орнатылмаған.';

  @override
  String get profileCommercialSetByUser =>
      'Белгіні пайдаланушының өзі орнатқан.';

  @override
  String get profileCommercialSetByModerator => 'Белгіні модератор орнатқан.';

  @override
  String get profileCommercialHelp =>
      'Пайдаланушы модератор орнатқан белгіні өшіре алмайды. Ескерту үшін өтініш арқылы әрекет қолданыңыз.';

  @override
  String get profileCommercialSet => 'Белгіні орнату';

  @override
  String get profileCommercialClear => 'Белгіні алу';

  @override
  String get profileCommercialSetTitle => '«Коммерциялық» белгісін орнату';

  @override
  String get profileCommercialSetDescription =>
      'Қолданбадан тыс ақы алатын пайдаланушы үшін. Өзгеріс сіздің себебіңізбен жазылады.';

  @override
  String get profileCommercialClearTitle => '«Коммерциялық» белгісін алу';

  @override
  String get profileCommercialClearDescription =>
      'Белгі профильден алынады. Өзгеріс сіздің себебіңізбен жазылады.';

  @override
  String get profileCommercialWasSet => 'Белгі орнатылды';

  @override
  String get profileCommercialWasCleared => 'Белгі алынды';

  @override
  String get failStaffEmailTaken => 'Мұндай поштасы бар аккаунт бұрыннан бар.';

  @override
  String get failStaffEmergencyRole =>
      'Апаттық аккаунт суперәкімші рөлінде болуы керек.';

  @override
  String get failStaffSelfChange =>
      'Өз рөліңізді өзгертуге немесе аккаунтты өшіруге болмайды.';

  @override
  String get failStaffLastSuperAdmin =>
      'Соңғы белсенді суперәкімшіні төмендетуге немесе өшіруге болмайды.';

  @override
  String get failStaffNotFound => 'Қызметкер аккаунты табылмады.';

  @override
  String get usersLinkStaff => 'Қызметкер аккаунттары';

  @override
  String get staffTitle => 'Қызметкер аккаунттары';

  @override
  String get staffSubtitle => 'Әкімшілікке кімнің қандай рөлмен қолжетімі бар';

  @override
  String get staffEmptyTitle => 'Қызметкер аккаунттары жоқ';

  @override
  String get staffEmptyDescription => 'Алғашқы қызметкер аккаунтын жасаңыз.';

  @override
  String get staffCreate => 'Аккаунт жасау';

  @override
  String get staffColumnName => 'Аты';

  @override
  String get staffColumnEmail => 'Эл. пошта';

  @override
  String get staffColumnRole => 'Рөлі';

  @override
  String get staffColumnState => 'Күйі';

  @override
  String get staffColumnLastSignIn => 'Соңғы кіру';

  @override
  String get staffColumnActions => 'Әрекеттер';

  @override
  String get staffNeverSignedIn => 'Кірмеген';

  @override
  String get staffEmergencyMarker => 'Апаттық';

  @override
  String get staffRoleSuperAdmin => 'Суперәкімші';

  @override
  String get staffRoleAdmin => 'Әкімші';

  @override
  String get staffRoleModerator => 'Модератор';

  @override
  String get staffRoleSupport => 'Қолдау';

  @override
  String get staffStateInvited => 'Шақырылған';

  @override
  String get staffStateActive => 'Белсенді';

  @override
  String get staffStateLocked => 'Бұғатталған';

  @override
  String get staffStateDisabled => 'Өшірілген';

  @override
  String staffActionSemantics(String action, String name) {
    return '$action: $name';
  }

  @override
  String get staffDisableAction => 'Өшіру';

  @override
  String get staffEnableAction => 'Қосу';

  @override
  String get staffCreateTitle => 'Қызметкер аккаунтын жасау';

  @override
  String get staffCreateDescription =>
      'Жаңа қызметкер құпиясөзді орнату үшін бір реттік сілтеме алады. Ол аккаунт жасалған соң бір рет көрсетіледі.';

  @override
  String get staffCreateSubmit => 'Аккаунт жасау';

  @override
  String get staffEmailLabel => 'Эл. пошта';

  @override
  String get staffEmailInvalid =>
      'Email мекенжайын енгізіңіз, мысалы name@example.com';

  @override
  String get staffNameInvalid => '2-ден 40-қа дейін таңба енгізіңіз';

  @override
  String get staffNameLabel => 'Көрсетілетін аты';

  @override
  String get staffNameHelper => '2-ден 40 таңбаға дейін';

  @override
  String get staffRoleLabel => 'Рөлі';

  @override
  String get staffEmergencyLabel => 'Апаттық әкімші аккаунты';

  @override
  String get staffEmergencyDescription => 'Тек суперәкімші рөлімен.';

  @override
  String get staffNewRoleLabel => 'Жаңа рөл';

  @override
  String get staffRoleChangeTitle => 'Рөлді өзгерту';

  @override
  String staffRoleChangeDescription(String name) {
    return '$name үшін жаңа рөлді таңдаңыз. Өзгеріс себебіңізбен жазылады.';
  }

  @override
  String get staffRoleChangeSubmit => 'Рөлді өзгерту';

  @override
  String get staffRoleChanged => 'Рөл өзгертілді';

  @override
  String get staffDisableTitle => 'Аккаунтты өшіру';

  @override
  String staffDisableDescription(String name) {
    return '$name енді кіре алмайды, барлық сессиялар аяқталады.';
  }

  @override
  String get staffDisableSubmit => 'Өшіру';

  @override
  String get staffDisabled => 'Аккаунт өшірілді';

  @override
  String get staffEnableTitle => 'Аккаунтты қосу';

  @override
  String staffEnableDescription(String name) {
    return '$name қазіргі құпиясөзбен қайта кіре алады.';
  }

  @override
  String get staffEnableSubmit => 'Қосу';

  @override
  String get staffEnabled => 'Аккаунт қосылды';

  @override
  String get staffRevokeTitle => 'Барлық жерден шығару';

  @override
  String staffRevokeDescription(String name) {
    return '$name барлық сессиясы бірден аяқталады.';
  }

  @override
  String get staffRevokeSubmit => 'Сессияларды аяқтау';

  @override
  String get staffRevoked => 'Қызметкер барлық жерден шығарылды';

  @override
  String get staffReissueTitle => 'Жаңа сілтеме беру';

  @override
  String staffReissueDescription(String name) {
    return 'Ұмытылған құпиясөз үшін. $name құпиясөзі бірден жұмыс істемейді, бұрынғы сілтемелер жарамсыз, барлық сессия аяқталады. Жаңа сілтеме бір рет көрсетіледі.';
  }

  @override
  String get staffReissueSubmit => 'Сілтеме беру';

  @override
  String get staffReissued => 'Жаңа сілтеме берілді';

  @override
  String get staffLinkTitle => 'Құпиясөзді орнату сілтемесі';

  @override
  String staffLinkDescription(String name, String expires) {
    return 'Бұл сілтемені $name адамына жеке беріңіз. Ол бір рет жұмыс істейді және $expires мерзімі аяқталады.';
  }

  @override
  String get staffLinkSemantics => 'Бір реттік орнату сілтемесі';

  @override
  String get staffLinkCopy => 'Сілтемені көшіру';

  @override
  String get staffLinkCopied => 'Сілтеме көшірілді';

  @override
  String get staffLinkDone => 'Дайын';

  @override
  String get staffLinkOnceTitle => 'Бір рет көрсетіледі';

  @override
  String get staffLinkOnceMessage =>
      'Терезе жабылған соң сілтемені қайта көрсету мүмкін емес. Жаңасын беруге болады.';

  @override
  String userDocumentTitle(String id) {
    return 'Пайдаланушы $id';
  }
}
