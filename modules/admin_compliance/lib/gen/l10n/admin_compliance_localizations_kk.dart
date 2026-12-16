// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminComplianceLocalizationsKk extends AdminComplianceLocalizations {
  AdminComplianceLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get complianceRetry => 'Қайталау';

  @override
  String get complianceRefresh => 'Жаңарту';

  @override
  String get complianceClose => 'Жабу';

  @override
  String get complianceLoading => 'Жүктелуде';

  @override
  String get complianceNone => '—';

  @override
  String get complianceOfflineTitle => 'Байланыс жоқ';

  @override
  String get complianceOfflineDescription =>
      'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get complianceErrorTitle => 'Жүктеу мүмкін болмады';

  @override
  String get complianceErrorDescription =>
      'Бірдеңе дұрыс болмады. Сәлден кейін қайталап көріңіз.';

  @override
  String get complianceErrorForbidden =>
      'Бұл бет сіздің рөліңізге қолжетімсіз.';

  @override
  String get complianceErrorValidation =>
      'Сүзгілер дұрыс емес. Түзетіп, қайта қолданыңыз.';

  @override
  String get complianceErrorEntryNotFound => 'Бұл жазба енді жоқ.';

  @override
  String get complianceActorSystem => 'Жүйе';

  @override
  String get complianceActorEmergency => 'Апаттық әкімші';

  @override
  String get complianceActorUnknown => 'Белгісіз орындаушы';

  @override
  String get complianceRoleSuperAdmin => 'Суперәкімші';

  @override
  String get complianceRoleAdmin => 'Әкімші';

  @override
  String get complianceRoleModerator => 'Модератор';

  @override
  String get complianceRoleSupport => 'Қолдау';

  @override
  String get complianceFiltersTitle => 'Сүзгілер';

  @override
  String get complianceFiltersActive => 'Сүзгілер (қосулы)';

  @override
  String get complianceFilterApply => 'Қолдану';

  @override
  String get complianceFilterReset => 'Тазарту';

  @override
  String get complianceFilterFrom => 'Басталу күні';

  @override
  String get complianceFilterTo => 'Аяқталу күні';

  @override
  String get complianceFilterSelect => 'Таңдау';

  @override
  String get complianceFilterRangeError =>
      'Аяқталу күні басталу күнінен ерте болмауы керек.';

  @override
  String get complianceFilterIdError => 'Дұрыс идентификатор (UUID) енгізіңіз.';

  @override
  String get complianceFilterIdHelper => 'Идентификатор (UUID).';

  @override
  String compliancePagination(int page, int total) {
    return '$page-бет, барлығы $total';
  }

  @override
  String get complianceHomeTitle =>
      'Журналдар, құқықтық құжаттар және баптаулар';

  @override
  String get complianceHomeDescription =>
      'Журналдарды оқып, құқықтық құжаттар мен қолданба баптауларын өзекті күйде ұстаңыз. Рөліңіз өзгерте алмайтын нәрсе тек оқуға арналған.';

  @override
  String complianceHomeOpenSemantics(String title) {
    return 'Ашу: $title';
  }

  @override
  String get complianceEntryActionLog => 'Әрекеттер журналы';

  @override
  String get complianceEntryActionLogDescription =>
      'Қызметкерлер мен жүйенің барлық әрекеті, жаңалары бірінші.';

  @override
  String get complianceEntryAccessLog => 'Қолжетімділік журналы';

  @override
  String get complianceEntryAccessLogDescription =>
      'Толық профильді немесе істі қарау, экспорттау және жою әрекеттерінің бәрі.';

  @override
  String get actionLogTitle => 'Әрекеттер журналы';

  @override
  String get actionLogDescription =>
      'Жаңалары бірінші. Мәліметтерді көру үшін жолды ашыңыз.';

  @override
  String get actionLogImmutableTitle =>
      'Жазбаларды өзгертуге немесе жоюға болмайды';

  @override
  String get actionLogImmutableMessage =>
      'Әр жазба алдыңғысымен байланысты, сондықтан журналды тек толықтыруға болады.';

  @override
  String get actionLogTableLabel => 'Әрекеттер журналының жазбалары';

  @override
  String get actionLogEmptyTitle => 'Жазбалар әлі жоқ';

  @override
  String get actionLogEmptyDescription =>
      'Мұнда қызметкерлердің әрекеттері көрсетіледі.';

  @override
  String get actionLogEmptyFilteredTitle => 'Сүзгілер бойынша ештеңе табылмады';

  @override
  String get actionLogEmptyFilteredDescription =>
      'Сүзгілерді өзгертіңіз немесе тазалаңыз.';

  @override
  String get actionLogColumnTime => 'Уақыт';

  @override
  String get actionLogColumnActor => 'Орындаушы';

  @override
  String get actionLogColumnAction => 'Әрекет';

  @override
  String get actionLogColumnModule => 'Модуль';

  @override
  String get actionLogColumnObject => 'Нысан';

  @override
  String get actionLogColumnActions => 'Әрекеттер';

  @override
  String get actionLogOpen => 'Мәліметтер';

  @override
  String actionLogOpenSemantics(String action) {
    return 'Мәліметтер: $action';
  }

  @override
  String get actionLogFiltersSubtitle =>
      'Журналды орындаушы, нысан, іс немесе уақыт бойынша тарылтыңыз.';

  @override
  String get actionLogFilterActor => 'Орындаушы';

  @override
  String get actionLogFilterAction => 'Әрекет';

  @override
  String get actionLogFilterActionHelper =>
      'Толық код, мысалы reports.case.replied.';

  @override
  String get actionLogFilterModule => 'Модуль';

  @override
  String get actionLogFilterObjectType => 'Нысан түрі';

  @override
  String get actionLogFilterObjectId => 'Нысан';

  @override
  String get actionLogFilterCase => 'Іс';

  @override
  String get actionLogFilterEmergency => 'Тек апаттық әкімші';

  @override
  String get actionLogFilterEmergencyDescription =>
      'Апаттық әкімші тіркелгісінің барлық әрекетін көрсетеді.';

  @override
  String get actionLogEntryTitle => 'Әрекеттер журналының жазбасы';

  @override
  String get actionLogEntryDescription =>
      'Жазба сервер сақтаған күйінде. Оны өзгертуге болмайды.';

  @override
  String get actionLogFactObjectId => 'Нысан идентификаторы';

  @override
  String get actionLogFactCase => 'Іс';

  @override
  String get actionLogFactRule => 'Ереже';

  @override
  String get actionLogFactReason => 'Себебі';

  @override
  String get actionLogFactEvidence => 'Дәлел';

  @override
  String get actionLogFactAuthorityOrder => 'Органның талабы';

  @override
  String get actionLogFactRequest => 'Сұрау';

  @override
  String get actionLogDetailsTitle => 'Жазылған мәліметтер';

  @override
  String get actionLogChainHashTitle => 'Тізбек хэші';

  @override
  String actionLogChainHashSemantics(String hash) {
    return 'Тізбек хэші $hash';
  }

  @override
  String get accessLogTitle => 'Қолжетімділік журналы';

  @override
  String get accessLogDescription =>
      'Жеке деректерді кім, қашан және не үшін қарады немесе шығарды.';

  @override
  String get accessLogNoticeTitle => 'Жазбалар 12 айдан кейін жойылады';

  @override
  String get accessLogNoticeMessage =>
      'Бұл журналды оқудың өзі де жазылады. Жазбаларды өзгертуге немесе жоюға болмайды.';

  @override
  String get accessLogTableLabel => 'Қолжетімділік журналының жазбалары';

  @override
  String get accessLogEmptyTitle => 'Жазбалар әлі жоқ';

  @override
  String get accessLogEmptyDescription =>
      'Мұнда жеке деректерді қарау және экспорттау әрекеттері көрсетіледі.';

  @override
  String get accessLogEmptyFilteredTitle => 'Сүзгілер бойынша ештеңе табылмады';

  @override
  String get accessLogColumnTime => 'Уақыт';

  @override
  String get accessLogColumnActor => 'Орындаушы';

  @override
  String get accessLogColumnKind => 'Қолжетімділік';

  @override
  String get accessLogColumnObject => 'Нысан';

  @override
  String get accessLogColumnReason => 'Себебі';

  @override
  String get accessLogColumnRemoved => 'Жойылатын күн';

  @override
  String get accessLogFiltersSubtitle =>
      'Журналды орындаушы, түрі, нысан немесе уақыт бойынша тарылтыңыз.';

  @override
  String get accessLogFilterKind => 'Қолжетімділік түрі';

  @override
  String get accessKindProfileView => 'Толық профильді қарау';

  @override
  String get accessKindCaseView => 'Істі қарау';

  @override
  String get accessKindEventView => 'Іс-шараны қарау';

  @override
  String get accessKindBlocksView => 'Бұғаттауларды қарау';

  @override
  String get accessKindInvitationFileView => 'Шақыру құжатын қарау';

  @override
  String get accessKindPhoneSearch => 'Телефон бойынша іздеу';

  @override
  String get accessKindDataExport => 'Деректерді экспорттау';

  @override
  String get accessKindDeletion => 'Жою';

  @override
  String get accessKindCsvExport => 'CSV экспорттау';

  @override
  String get accessKindAccessLogView => 'Қолжетімділік журналын қарау';

  @override
  String get accessKindUnknown => 'Басқа қолжетімділік';

  @override
  String get complianceHomeEmptyTitle => 'Әзірше ашатын ештеңе жоқ';

  @override
  String get complianceHomeEmptyDescription =>
      'Мұнда осы бөлімнің рөліңізге қолжетімді беттері көрсетіледі.';

  @override
  String get actionLogSessionEmergency => 'Апаттық';

  @override
  String get complianceEntryLegal => 'Құқықтық құжаттар';

  @override
  String get complianceEntryLegalDescription =>
      'Шарттар, саясаттар және келісімдердің қазақ, орыс және ағылшын тілдеріндегі нұсқалары.';

  @override
  String get legalTitle => 'Құқықтық құжаттар';

  @override
  String get legalDescription =>
      'Барлық құжаттың барлық нұсқасы. Мәтіндерді жазу, жариялау немесе күшіне енгізу үшін нұсқаны ашыңыз.';

  @override
  String get legalDescriptionReadOnly =>
      'Барлық құжаттың барлық нұсқасы. Рөліңіз оларды оқи алады, бірақ өзгерте алмайды.';

  @override
  String get legalTableLabel => 'Құқықтық құжаттардың нұсқалары';

  @override
  String get legalEmptyTitle => 'Нұсқалар әлі жоқ';

  @override
  String get legalEmptyDescription => 'Құжатты бастау үшін жоба жасаңыз.';

  @override
  String get legalEmptyFilteredTitle => 'Сүзгілер бойынша ештеңе табылмады';

  @override
  String get legalNewVersion => 'Жаңа нұсқа';

  @override
  String get legalFilterType => 'Құжат';

  @override
  String get legalFilterStatus => 'Күйі';

  @override
  String get legalColumnType => 'Құжат';

  @override
  String get legalColumnVersion => 'Нұсқа';

  @override
  String get legalColumnState => 'Күйі';

  @override
  String get legalColumnEffective => 'Күшіне енеді';

  @override
  String get legalColumnConsent => 'Жаңа келісім';

  @override
  String get legalColumnLanguages => 'Мәтіндер';

  @override
  String get legalConsentAsked => 'Пайдаланушылардан сұралады';

  @override
  String get legalConsentNotAsked => 'Сұралмайды';

  @override
  String get legalTypeTermsOfService => 'Пайдаланушы келісімі';

  @override
  String get legalTypePrivacyPolicy => 'Құпиялылық саясаты';

  @override
  String get legalTypePersonalDataConsent => 'Жеке деректерді өңдеуге келісім';

  @override
  String get legalTypeConsentC2Location => 'Геолокацияға келісім';

  @override
  String get legalTypeConsentC5Marketing => 'Жарнамалық хабарламаларға келісім';

  @override
  String get legalTypeCommunityRules => 'Қауымдастық ережелері';

  @override
  String get legalTypeOrganizerTerms => 'Ұйымдастырушылар шарттары';

  @override
  String get legalTypeModerationPolicy => 'Модерация саясаты';

  @override
  String get legalStatusDraft => 'Жоба';

  @override
  String get legalStatusAnnounced => 'Жарияланды';

  @override
  String get legalStatusEffective => 'Күшінде';

  @override
  String get legalStatusSuperseded => 'Ауыстырылды';

  @override
  String get legalLanguageKk => 'Қазақша (KK)';

  @override
  String get legalLanguageRu => 'Орысша (RU)';

  @override
  String get legalLanguageEn => 'Ағылшынша (EN)';

  @override
  String get legalLanguageSwitch => 'Мәтін тілі';

  @override
  String get legalErrorTitle => 'Сақтау мүмкін болмады';

  @override
  String get legalErrorVersionExists => 'Құжаттың мұндай нұсқасы бұрыннан бар.';

  @override
  String get legalErrorVersionNotIncreasing =>
      'Нұсқа құжаттың барлық бар нұсқасынан үлкен болуы керек.';

  @override
  String get legalErrorTextsMissing =>
      'Алдымен қазақ және орыс тілдеріндегі мәтіндерді жазыңыз.';

  @override
  String get legalErrorNoticeTooShort =>
      'Нұсқа кемінде 10 күнтізбелік күннен кейін күшіне енуі керек.';

  @override
  String get legalErrorAlreadyAnnounced =>
      'Бұл құжаттың басқа нұсқасы бұрыннан жарияланған.';

  @override
  String get legalErrorNotDraft =>
      'Тек жобаны өзгертуге болады. Бет ағымдағы күйді көрсетеді.';

  @override
  String get legalErrorNotFirstVersion =>
      'Құжаттың тек бірінші нұсқасын бірден күшіне енгізуге болады. Бұл нұсқаны жариялаңыз.';

  @override
  String get legalErrorNotFound => 'Бұл нұсқа енді жоқ.';

  @override
  String get legalNotFoundTitle => 'Нұсқа табылмады';

  @override
  String get legalNotFoundDescription =>
      'Бұл мекенжайда құқықтық құжаттың нұсқасы жоқ.';

  @override
  String get legalNotFoundBack => 'Құжаттарға';

  @override
  String get legalErrorValidation =>
      'Кейбір өрістер дұрыс емес. Түзетіп, қайталап көріңіз.';

  @override
  String get legalCreateTitle => 'Жаңа нұсқа';

  @override
  String get legalCreateDescription =>
      'Жоба жасайды. Одан кейін оның мәтіндерін жазыңыз.';

  @override
  String get legalCreateAction => 'Жоба жасау';

  @override
  String get legalCancel => 'Бас тарту';

  @override
  String get legalCreateTypeError => 'Құжатты таңдаңыз.';

  @override
  String get legalCreateVersionLabel => 'Нұсқа';

  @override
  String get legalCreateVersionHelper =>
      'Негізгі және қосымша бөлік, мысалы 1.1. Нұсқа барлық бар нұсқадан үлкен болуы керек.';

  @override
  String get legalCreateVersionError =>
      'Нұсқаны екі сан түрінде енгізіңіз, мысалы 1.1.';

  @override
  String get legalReconsentLabel => 'Пайдаланушылардан жаңа келісім сұрау';

  @override
  String get legalReconsentDescription =>
      'Елеулі өзгеріс кезінде таңдаңыз: пайдаланушылардан келесі іске қосуда немесе кіруде сұралады.';

  @override
  String legalVersionHeading(String type, String version) {
    return '$type $version';
  }

  @override
  String get legalFactAnnounced => 'Жарияланған';

  @override
  String get legalFactEffective => 'Күшіне енеді';

  @override
  String get legalFactSuperseded => 'Ауыстырылған';

  @override
  String get legalAuthoritativeTitle => 'Қазақша және орысша мәтіндер негізгі';

  @override
  String get legalAuthoritativeMessage => 'Ағылшынша мәтін — көмекші аударма.';

  @override
  String get legalTextsMissingTitle => 'Мәтіндер жеткіліксіз';

  @override
  String get legalTextsMissingMessage =>
      'Бұл нұсқаны жариялау немесе күшіне енгізу алдында қазақша және орысша мәтіндерді жазыңыз.';

  @override
  String get legalTextTitle => 'Тақырып';

  @override
  String get legalTextSummary => 'Негізгі шарттардың қысқаша мазмұны';

  @override
  String get legalTextSummaryHelper =>
      'Пайдаланушылар толық мәтінді ашпас бұрын көретін мазмұн.';

  @override
  String get legalTextBody => 'Толық мәтін';

  @override
  String get legalTextBodyHelper => 'Markdown.';

  @override
  String get legalTextRequired => 'Бұл өріс міндетті.';

  @override
  String legalTextSave(String language) {
    return 'Мәтінді сақтау ($language)';
  }

  @override
  String get legalTextSaved => 'Мәтін сақталды.';

  @override
  String get legalTextMissing => 'Бұл тілде мәтін әлі жоқ.';

  @override
  String legalAnnounceTitle(String type, String version) {
    return 'Жариялау: $type $version';
  }

  @override
  String get legalAnnounceDescription =>
      'Пайдаланушыларға хабарландыру жіберіледі. Нұсқа таңдалған күні, кемінде 10 күнтізбелік күннен кейін күшіне енеді.';

  @override
  String get legalAnnounceAction => 'Жариялау';

  @override
  String get legalAnnounceDateLabel => 'Күшіне енетін күн';

  @override
  String get legalAnnounceDateHelper => 'Кемінде 10 күнтізбелік күннен кейін.';

  @override
  String get legalAnnounceDateError =>
      'Кемінде 10 күнтізбелік күннен кейінгі күнді таңдаңыз.';

  @override
  String legalPublishTitle(String type, String version) {
    return 'Қазір күшіне енгізу: $type $version';
  }

  @override
  String get legalPublishDescription =>
      'Бұл құжаттың бірінші нұсқасы, сондықтан ол бірден күшіне енеді. Мұны болдырмау мүмкін емес.';

  @override
  String get legalPublishAction => 'Қазір күшіне енгізу';

  @override
  String get complianceEntryAppConfig => 'Қолданба нұсқалары';

  @override
  String get complianceEntryAppConfigDescription =>
      'Платформалар бойынша қолданбаның соңғы және ең төменгі нұсқасы.';

  @override
  String get appConfigUpdated => 'Жаңартылған';

  @override
  String get appConfigUrlError =>
      'https:// немесе http:// деп басталатын веб-мекенжайды енгізіңіз.';

  @override
  String get appConfigErrorVersionOrder =>
      'Ең төменгі нұсқа соңғы нұсқадан жоғары болмауы керек.';

  @override
  String get appConfigErrorKeyUnknown => 'Мұндай параметр жоқ.';

  @override
  String get appConfigErrorValueType =>
      'Мән бұл параметрдің түріне сәйкес келмейді.';

  @override
  String get appConfigErrorValidation =>
      'Кейбір өрістер дұрыс емес. Түзетіп, қайталап көріңіз.';

  @override
  String get appPlatformIos => 'iOS';

  @override
  String get appPlatformAndroid => 'Android';

  @override
  String get appPlatformWeb => 'Веб';

  @override
  String get appVersionsTitle => 'Қолданба нұсқалары';

  @override
  String get appVersionsMandatoryTitle =>
      'Ең төменгі нұсқаны көтеру жаңартуды міндетті етеді';

  @override
  String get appVersionsMandatoryMessage =>
      'Ең төменгі нұсқадан ескі қолданбалар кез келген әрекеттен бұрын жаңартылуы керек. Соңғы нұсқаға жаңарту міндетті емес болып қалады.';

  @override
  String get appVersionEdit => 'Өзгерту';

  @override
  String appVersionEditSemantics(String platform) {
    return 'Нұсқаларды өзгерту: $platform';
  }

  @override
  String get appVersionLatest => 'Соңғы нұсқа';

  @override
  String get appVersionMinimum => 'Ең төменгі нұсқа';

  @override
  String get appVersionStoreUrl => 'Дүкендегі мекенжай';

  @override
  String appVersionDialogTitle(String platform) {
    return 'Нұсқалар: $platform';
  }

  @override
  String get appVersionDialogDescription =>
      'Ең төменгі нұсқаны көтеру ескі қолданбалар үшін жаңартуды міндетті етеді.';

  @override
  String get appVersionSave => 'Нұсқаларды сақтау';

  @override
  String get appVersionFormatHelper => 'Үш сан, мысалы 1.4.0.';

  @override
  String get appVersionMinimumHelper =>
      'Үш сан, мысалы 1.2.0. Соңғы нұсқадан жоғары емес.';

  @override
  String get appVersionFormatError =>
      'Нұсқаны үш сан түрінде енгізіңіз, мысалы 1.4.0.';

  @override
  String get complianceEntryServerConfig => 'Параметрлер және жұмыс күндері';

  @override
  String get complianceEntryServerConfigDescription =>
      'Бапталатын сервер параметрлері және мерзімдер есептелетін жұмыс күндері күнтізбесі.';

  @override
  String get serverConfigTitle => 'Параметрлер және жұмыс күндері';

  @override
  String get serverConfigTabParameters => 'Параметрлер';

  @override
  String get serverConfigTabCalendar => 'Жұмыс күндері';

  @override
  String get parametersReviewTitle =>
      'Кейбір іс-шаралар әрдайым қаралуда қалады';

  @override
  String get parametersReviewMessage =>
      'Пилоттық режим қалай бапталса да, екі адамға арналған, жынысы бойынша шектелген және сәйкестігі екіұшты іс-шаралар қаралуда қалады.';

  @override
  String get parametersTitle => 'Сервер параметрлері';

  @override
  String get parametersDescription =>
      'Серверді баптау үшін мәнді өзгертіңіз. Әр өзгеріс себебімен бірге жазылады.';

  @override
  String get parametersDescriptionReadOnly =>
      'Рөліңіз параметрлерді оқи алады, бірақ өзгерте алмайды.';

  @override
  String get parametersTableLabel => 'Сервер параметрлері';

  @override
  String get parametersEmptyTitle => 'Параметрлер жоқ';

  @override
  String get parametersEmptyDescription =>
      'Параметрлер модуль қосқан соң осы жерде пайда болады.';

  @override
  String get parametersColumnKey => 'Параметр';

  @override
  String get parametersColumnDescription => 'Не үшін';

  @override
  String get parametersColumnValue => 'Мәні';

  @override
  String get parameterOn => 'Қосулы';

  @override
  String get parameterOff => 'Өшірулі';

  @override
  String parameterEditSemantics(String key) {
    return 'Өзгерту: $key';
  }

  @override
  String parameterDialogTitle(String key) {
    return 'Өзгерту: $key';
  }

  @override
  String get parameterSave => 'Мәнді сақтау';

  @override
  String get parameterEnabled => 'Қосулы';

  @override
  String get parameterValue => 'Мәні';

  @override
  String get parameterNumberError => 'Бүтін сан енгізіңіз.';

  @override
  String get parameterReason => 'Себебі';

  @override
  String get parameterReasonHelper =>
      '5-тен 1000 таңбаға дейін. Ол әрекеттер журналында сақталады.';

  @override
  String get parameterReasonError =>
      '5-тен 1000 таңбаға дейінгі себепті жазыңыз.';

  @override
  String get calendarAppliesTitle => 'Өзгеріс осы сәттен бастап қолданылады';

  @override
  String get calendarAppliesMessage =>
      'Ол өзгерістен кейін есептелген мерзімдерге қолданылады. Сақталған мерзімдер қайта есептелмейді.';

  @override
  String get calendarTitle => 'Жұмыс күндері күнтізбесі';

  @override
  String get calendarDescription =>
      'Дүйсенбіден жұмаға дейінгі тәртіптен өзгеше күндер: мерекелер және ауыстырылған жұмыс күндері.';

  @override
  String get calendarTableLabel => 'Жұмыс күндері күнтізбесі';

  @override
  String get calendarEmptyTitle => 'Белгіленген күндер жоқ';

  @override
  String get calendarEmptyDescription =>
      'Барлық күн дүйсенбіден жұмаға дейінгі тәртіппен жүреді.';

  @override
  String get calendarColumnDay => 'Күн';

  @override
  String get calendarColumnState => 'Күн түрі';

  @override
  String get calendarColumnNote => 'Ескертпе';

  @override
  String get calendarWorking => 'Жұмыс күні';

  @override
  String get calendarNonWorking => 'Демалыс күні';

  @override
  String get calendarMarkDay => 'Күнді белгілеу';

  @override
  String calendarEditSemantics(String day) {
    return 'Өзгерту: $day';
  }

  @override
  String get calendarDialogTitle => 'Күнді белгілеу';

  @override
  String get calendarSave => 'Күнді сақтау';

  @override
  String get calendarDayError => 'Күнді енгізіңіз.';

  @override
  String get calendarNoteError => 'Ескертпе 200 таңбаға дейін болуы мүмкін.';

  @override
  String get complianceEntryIncidents => 'Деректерді қорғау инциденттері';

  @override
  String get complianceEntryIncidentsDescription =>
      'Инцидентті тіркеп, уәкілетті органды хабардар ету уақытын қадағалаңыз.';

  @override
  String get incidentsTitle => 'Деректерді қорғау инциденттері';

  @override
  String get incidentsDescription =>
      'Дербес деректер инциденттері және уәкілетті органды хабардар ету мерзімі: анықталған сәттен бастап бір жұмыс күні.';

  @override
  String get incidentsTableLabel => 'Деректерді қорғау инциденттері';

  @override
  String get incidentsEmptyTitle => 'Инциденттер жоқ';

  @override
  String get incidentsEmptyDescription =>
      'Әзірге ешқандай инцидент тіркелмеген.';

  @override
  String get incidentsEmptyFilteredTitle => 'Бұл мәртебедегі инциденттер жоқ';

  @override
  String get incidentsEmptyFilteredDescription => 'Басқа мәртебені таңдаңыз.';

  @override
  String get incidentsRegister => 'Инцидентті тіркеу';

  @override
  String get incidentsFilterAll => 'Барлығы';

  @override
  String get incidentsColumnNumber => 'Нөмірі';

  @override
  String get incidentsColumnTitle => 'Атауы';

  @override
  String get incidentsColumnStatus => 'Мәртебесі';

  @override
  String get incidentsColumnDiscovered => 'Анықталған';

  @override
  String get incidentsColumnDeadline => 'Орган үшін мерзім';

  @override
  String get incidentsColumnActions => 'Әрекеттер';

  @override
  String get incidentsOpen => 'Ашу';

  @override
  String incidentsOpenSemantics(String number) {
    return '$number инцидентін ашу';
  }

  @override
  String get incidentsOverdue => 'Мерзімі өтті';

  @override
  String get incidentsImmutableTitle =>
      'Инцидент жазбаларын өзгертуге болмайды';

  @override
  String get incidentsImmutableMessage =>
      'Әрбір өзгеріс — қадамдар журналындағы жаңа жазба. Инцидентті өңдеуге де, жоюға да болмайды.';

  @override
  String get incidentStatusOpen => 'Ашық';

  @override
  String get incidentStatusContained => 'Оқшауланған';

  @override
  String get incidentStatusAuthorityNotified => 'Орган хабардар етілді';

  @override
  String get incidentStatusUsersNotified => 'Пайдаланушылар хабардар етілді';

  @override
  String get incidentStatusRemediated => 'Жойылды';

  @override
  String get incidentStatusClosed => 'Жабылған';

  @override
  String get incidentClassificationUndetermined => 'Әлі бағаланбаған';

  @override
  String get incidentClassificationPersonalDataBreach =>
      'Дербес деректерді қорғаудың бұзылуы';

  @override
  String get incidentClassificationNotBreach =>
      'Дербес деректерді қорғаудың бұзылуы емес';

  @override
  String incidentRegisteredMessage(String number, String deadline) {
    return '$number инциденті тіркелді. Орган үшін мерзім: $deadline.';
  }

  @override
  String get incidentErrorFutureDiscovery =>
      'Анықталған уақыт болашақта болмауы керек.';

  @override
  String get incidentErrorNotFound => 'Бұл инцидент енді жоқ.';

  @override
  String get incidentNotFoundTitle => 'Инцидент табылмады';

  @override
  String get incidentNotFoundDescription => 'Бұл мекенжайда инцидент жоқ.';

  @override
  String get incidentNotFoundBack => 'Инциденттерге';

  @override
  String get incidentErrorValidation =>
      'Форманы тексеріңіз: кейбір мәндер толтырылмаған немесе тым ұзын.';

  @override
  String get incidentErrorTitle => 'Тіркеу мүмкін болмады';

  @override
  String get incidentRegisterTitle => 'Инцидентті тіркеу';

  @override
  String get incidentRegisterDescription =>
      'Қазір белгілі нәрсені жазыңыз. Уәкілетті органды хабардар ету уақыты анықталған сәттен бастап есептеледі.';

  @override
  String get incidentRegisterSubmit => 'Тіркеу';

  @override
  String get incidentRegisterCancel => 'Бас тарту';

  @override
  String get incidentRegisterConfirm => 'Растау';

  @override
  String get incidentFieldTitle => 'Атауы';

  @override
  String get incidentFieldTitleHelper => 'Қысқа атау, 3-тен 200 таңбаға дейін.';

  @override
  String get incidentFieldDescription => 'Сипаттама';

  @override
  String get incidentFieldDescriptionHelper =>
      'Не болды, 10-нан 4000 таңбаға дейін.';

  @override
  String get incidentFieldDiscoveredDate => 'Анықталған күні';

  @override
  String get incidentFieldDiscoveredTime => 'Анықталған уақыты';

  @override
  String get incidentFieldResponsible => 'Жауапты тұлға';

  @override
  String get incidentFieldSystems => 'Жүйелер';

  @override
  String get incidentFieldSystemsHelper =>
      'Әсер еткен жүйелер, үтірмен бөлінген.';

  @override
  String get incidentFieldCategories => 'Деректер санаттары';

  @override
  String get incidentFieldCategoriesHelper =>
      'Мысалы, e-mail, телефон нөмірі. Үтірмен бөлінген.';

  @override
  String get incidentFieldSubjects => 'Адамдардың шамамен саны';

  @override
  String get incidentFieldSubjectsHelper =>
      'Әзірге белгісіз болса, бос қалдырыңыз.';

  @override
  String get incidentFieldConsequences => 'Ықтимал салдары';

  @override
  String get incidentFieldErrorTitle => '3-тен 200 таңбаға дейін енгізіңіз.';

  @override
  String get incidentFieldErrorDescription =>
      '10-нан 4000 таңбаға дейін енгізіңіз.';

  @override
  String get incidentFieldErrorResponsible =>
      '2-ден 200 таңбаға дейін енгізіңіз.';

  @override
  String get incidentFieldErrorSystems =>
      'Кемінде бір жүйені көрсетіңіз, әрқайсысы 100 таңбаға дейін.';

  @override
  String get incidentFieldErrorCategories => 'Әр санат 100 таңбаға дейін.';

  @override
  String get incidentFieldErrorSubjects =>
      'Бүтін сан енгізіңіз, 0 немесе одан көп.';

  @override
  String get incidentFieldErrorConsequences =>
      '4000 таңбадан аспайтын мәтін енгізіңіз.';

  @override
  String get incidentFieldErrorDiscovered =>
      'Анықталған уақыт болашақта болмауы керек.';

  @override
  String get incidentFactClassification => 'Баға';

  @override
  String get incidentFactDiscovered => 'Анықталған';

  @override
  String get incidentFactRegistered => 'Тіркелген';

  @override
  String get incidentFactRegisteredBy => 'Тіркеген';

  @override
  String get incidentFactResponsible => 'Жауапты тұлға';

  @override
  String get incidentFactSystems => 'Жүйелер';

  @override
  String get incidentFactCategories => 'Деректер санаттары';

  @override
  String get incidentFactSubjects => 'Адамдардың шамамен саны';

  @override
  String get incidentFactConsequences => 'Ықтимал салдары';

  @override
  String get incidentFactDescription => 'Сипаттама';

  @override
  String get incidentFactAuthorityDeadline => 'Орган үшін мерзім';

  @override
  String get incidentFactAuthorityNotified => 'Орган хабардар етілді';

  @override
  String get incidentFactUsersNotified => 'Пайдаланушылар хабардар етілді';

  @override
  String get incidentFactAlert => '75 % уақыт туралы ескерту';

  @override
  String get incidentFactNotYet => 'Әлі жоқ';

  @override
  String get incidentDeadlineOverdueTitle =>
      'Органды хабардар ету мерзімі өтті';

  @override
  String incidentDeadlineOverdueMessage(String deadline) {
    return 'Уәкілетті органды қазір хабардар етіп, қадамды жазыңыз. Мерзім: $deadline.';
  }

  @override
  String get incidentDeadlineAlertTitle => 'Уақыттың 75 %-нан астамы өтті';

  @override
  String incidentDeadlineAlertMessage(String deadline) {
    return 'Уәкілетті орган әлі хабардар етілмеген. Мерзім: $deadline.';
  }

  @override
  String get incidentLoading => 'Инцидент жүктелуде';

  @override
  String get incidentStepKindContain => 'Инцидентті оқшаулау';

  @override
  String get incidentStepKindAssess => 'Әсер еткен деректерді бағалау';

  @override
  String get incidentStepKindNotifyAuthority =>
      'Уәкілетті органды хабардар ету';

  @override
  String get incidentStepKindNotifyUsers =>
      'Зардап шеккен пайдаланушыларды хабардар ету';

  @override
  String get incidentStepKindRemediate => 'Салдарын жою';

  @override
  String get incidentStepKindDocument => 'Құжаттау';

  @override
  String get incidentStepKindNote => 'Ескертпе';

  @override
  String get incidentChecklistTitle => 'Чек-парақ';

  @override
  String get incidentChecklistNotDone => 'Әлі орындалмаған';

  @override
  String incidentChecklistDoneAt(String time) {
    return 'Орындалды $time';
  }

  @override
  String get incidentStepRecord => 'Қадамды жазу';

  @override
  String incidentStepRecordSemantics(String step) {
    return 'Қадамды жазу: $step';
  }

  @override
  String get incidentLogTitle => 'Қадамдар журналы';

  @override
  String get incidentLogDescription =>
      'Әр жазба енгізілгендей сақталады. Бұрынғы жазбаны толықтыру немесе түзету үшін ескертпе қосыңыз.';

  @override
  String get incidentLogDescriptionClosed =>
      'Әр жазба енгізілгендей сақталады.';

  @override
  String get incidentLogEmpty => 'Әзірге ешқандай қадам жазылмаған.';

  @override
  String get incidentLogAddNote => 'Ескертпе қосу';

  @override
  String incidentLogEntry(String step, String time, String who) {
    return '$step, $time, $who';
  }

  @override
  String incidentLogEvidence(String reference) {
    return 'Растау: $reference';
  }

  @override
  String incidentLogClassification(String value) {
    return 'Баға: $value';
  }

  @override
  String incidentStepDialogTitle(String step) {
    return 'Қадамды жазу: $step';
  }

  @override
  String get incidentStepDialogDescription =>
      'Жазба уақытымен және растауымен журналға қосылады. Кейін оны өзгертуге болмайды.';

  @override
  String get incidentNoteDialogTitle => 'Ескертпе қосу';

  @override
  String get incidentNoteDialogDescription =>
      'Ескертпе бұрынғы жазбаны толықтырады немесе түзетеді. Жазбаның өзі бұрынғыша қалады.';

  @override
  String get incidentStepDoneDate => 'Орындалған күні';

  @override
  String get incidentStepDoneTime => 'Орындалған уақыты';

  @override
  String get incidentStepEvidence => 'Растауға сілтеме';

  @override
  String get incidentStepEvidenceHelper =>
      'Сілтеме, өтініс нөмірі немесе файл атауы, 500 таңбаға дейін.';

  @override
  String get incidentStepNote => 'Ескертпе';

  @override
  String get incidentStepClassification => 'Баға';

  @override
  String get incidentStepErrorClassification => 'Бағаны таңдаңыз.';

  @override
  String get incidentStepErrorNote =>
      'Ескертпені енгізіңіз, 4000 таңбаға дейін.';

  @override
  String get incidentStepErrorEvidence =>
      '500 таңбадан аспайтын мәтін енгізіңіз.';

  @override
  String get incidentStepSubmit => 'Жазбаны сақтау';

  @override
  String get incidentStepCancel => 'Бас тарту';

  @override
  String get incidentStepConfirm => 'Растау';

  @override
  String get incidentStepErrorTitle => 'Сақтау мүмкін болмады';

  @override
  String get incidentErrorStepOrder =>
      'Алдыңғы қадамдар әлі орындалмаған немесе бұл қадам бұрын жазылған.';

  @override
  String get incidentErrorClassificationRequired =>
      'Дербес деректерге әсер еткенін таңдаңыз.';

  @override
  String get incidentErrorClosed =>
      'Инцидент жабылған, оны өзгертуге болмайды.';

  @override
  String get incidentErrorNoticeText =>
      'Хабарландыру мәтінін үш тілде енгізіңіз.';

  @override
  String get incidentAuthorityNoticeButton => 'Органға хабарландыру';

  @override
  String get incidentAuthorityNoticeTitle => 'Уәкілетті органға хабарландыру';

  @override
  String get incidentAuthorityNoticeDescription =>
      'Инцидент бойынша орысша және қазақша толтырылған. Оны әкімші панелінен тыс жіберіп, «Уәкілетті органды хабардар ету» қадамын жазыңыз.';

  @override
  String incidentAuthorityNoticeOperator(String name, String contact) {
    return 'Оператор: $name, $contact';
  }

  @override
  String get incidentAuthorityNoticeRu => 'Орысша';

  @override
  String get incidentAuthorityNoticeKk => 'Қазақша';

  @override
  String get incidentAuthorityNoticeCopy => 'Көшіру';

  @override
  String incidentAuthorityNoticeCopySemantics(String language) {
    return 'Хабарландыруды көшіру: $language';
  }

  @override
  String get incidentAuthorityNoticeCopied => 'Көшірілді';

  @override
  String get incidentNotifyButton => 'Пайдаланушыларды хабардар ету';

  @override
  String get incidentNotifyTitle => 'Пайдаланушыларды хабардар ету';

  @override
  String get incidentNotifyDescription =>
      'Хабарландыру қолданбада және push арқылы, әр адамның тілінде жіберіледі. Қажет болса, SMS қосыңыз.';

  @override
  String get incidentNotifyAudienceLabel => 'Хабарландыруды кім алады';

  @override
  String get incidentNotifyAudienceListed => 'Көрсетілген пайдаланушылар';

  @override
  String get incidentNotifyAudienceAll => 'Барлық белсенді пайдаланушылар';

  @override
  String get incidentNotifyUserIds => 'Пайдаланушы идентификаторлары';

  @override
  String get incidentNotifyUserIdsHelper =>
      'Әр жолға біреуден немесе үтірмен бөліңіз.';

  @override
  String get incidentNotifyUserIdsError =>
      'Кемінде бір дұрыс идентификатор (UUID) енгізіңіз.';

  @override
  String get incidentNotifySms => 'SMS арқылы да жіберу';

  @override
  String get incidentNotifySmsHelper =>
      'Қолданбадағы хабарландыру мен push әрқашан жіберіледі.';

  @override
  String get incidentNotifyTextRu => 'Хабарландыру мәтіні, орысша';

  @override
  String get incidentNotifyTextKk => 'Хабарландыру мәтіні, қазақша';

  @override
  String get incidentNotifyTextEn => 'Хабарландыру мәтіні, ағылшынша';

  @override
  String get incidentNotifyTextError => '1-ден 1000 таңбаға дейін енгізіңіз.';

  @override
  String get incidentNotifyReview => 'Қарап шығып жіберу';

  @override
  String get incidentNotifyConfirmTitle => 'Хабарландыруды жіберу керек пе?';

  @override
  String incidentNotifyConfirmMessage(String audience, String channels) {
    return 'Хабарландыру қазір жіберіледі: $audience, арналар: $channels. Оны кері қайтаруға болмайды.';
  }

  @override
  String incidentNotifyConfirmAudienceListed(int count) {
    return 'көрсетілген пайдаланушылар: $count';
  }

  @override
  String get incidentNotifyConfirmAudienceAll =>
      'барлық белсенді пайдаланушыларға';

  @override
  String get incidentNotifyChannelsInAppPush => 'қолданба және push';

  @override
  String get incidentNotifyChannelsWithSms => 'қолданба, push және SMS';

  @override
  String get incidentNotifySend => 'Жіберу';

  @override
  String get incidentNotifyBack => 'Артқа';

  @override
  String get incidentNoticesTitle =>
      'Пайдаланушыларға жіберілген хабарландырулар';

  @override
  String get incidentNoticesEmpty =>
      'Пайдаланушыларға әлі ештеңе жіберілмеген.';

  @override
  String incidentNoticeLine(
    String time,
    String audience,
    int count,
    String channels,
    String who,
  ) {
    return '$time: $audience, алушылар: $count, $channels, $who';
  }

  @override
  String get incidentNoticeAudienceListed => 'көрсетілген пайдаланушылар';

  @override
  String get incidentNoticeAudienceAll => 'барлық белсенді пайдаланушылар';

  @override
  String get incidentChannelInApp => 'қолданба';

  @override
  String get incidentChannelPush => 'push-хабарлама';

  @override
  String get incidentChannelSms => 'SMS-хабарлама';

  @override
  String get incidentChecklistDone => 'Орындалды';

  @override
  String get incidentCloseSection => 'Инцидентті жабу';

  @override
  String get incidentCloseSectionHint =>
      'Оны себебімен және түзетуімен жабыңыз. Жабылған инцидентті қайта ашуға, өзгертуге немесе жоюға болмайды.';

  @override
  String get incidentCloseButton => 'Инцидентті жабу';

  @override
  String get incidentCloseTitle => 'Инцидентті жабу';

  @override
  String get incidentCloseDescription =>
      'Себебі мен түзетуін жазыңыз. Жабылғаннан кейін инцидентті қайта ашуға, өзгертуге немесе жоюға болмайды.';

  @override
  String get incidentCloseNotBreachNote =>
      'Бағалау дербес деректерге әсер етпегенін көрсетті. Инцидент дербес деректерді қорғаудың бұзылуы емес ретінде, уәкілетті органды хабардар етусіз жабылады.';

  @override
  String get incidentCloseRootCause => 'Негізгі себебі';

  @override
  String get incidentCloseFix => 'Түзету';

  @override
  String get incidentCloseJustification =>
      'Неге бұл дербес деректерді қорғаудың бұзылуы емес';

  @override
  String get incidentCloseTextHelper => '5-тен 4000 таңбаға дейін.';

  @override
  String get incidentCloseTextError => '5-тен 4000 таңбаға дейін енгізіңіз.';

  @override
  String get incidentCloseSubmit => 'Инцидентті жабу';

  @override
  String get incidentCloseCancel => 'Бас тарту';

  @override
  String get incidentCloseErrorTitle => 'Жабу мүмкін болмады';

  @override
  String incidentErrorStepsIncomplete(String steps) {
    return 'Инцидентті әзірге жабуға болмайды. Жетіспейді: $steps.';
  }

  @override
  String get incidentErrorStepsIncompleteGeneric =>
      'Инцидентті әзірге жабуға болмайды: қадамдар жетіспейді.';

  @override
  String get incidentClosedTitle => 'Инцидент жабылды';

  @override
  String incidentClosedMessage(String time, String who) {
    return '$time жабылды, жапқан: $who. Оны қайта ашуға, өзгертуге немесе жоюға болмайды.';
  }

  @override
  String get incidentClosedSection => 'Жабу туралы жазба';

  @override
  String get incidentFactRootCause => 'Негізгі себебі';

  @override
  String get incidentFactFix => 'Түзету';

  @override
  String get incidentFactJustification =>
      'Неге бұл дербес деректерді қорғаудың бұзылуы емес';

  @override
  String get incidentErrorDateTimeRequired => 'Күні мен уақытын көрсетіңіз.';

  @override
  String get logActionAppConfigsCalendarDayUpdated =>
      'Күнтізбе күні өзгертілді';

  @override
  String get logActionAppConfigsMaintenanceWindowUpdated =>
      'Техникалық жұмыстар уақыты өзгертілді';

  @override
  String get logActionAppConfigsParameterUpdated =>
      'Сервер параметрі өзгертілді';

  @override
  String get logActionAppConfigsVersionUpdated =>
      'Қолданба нұсқасының ережесі өзгертілді';

  @override
  String get logActionAttendancesRecordAdded => 'Қатысу жазбасы қосылды';

  @override
  String get logActionAttendancesRecordRemoved => 'Қатысу жазбасы жойылды';

  @override
  String get logActionAuthStaffSignedIn => 'Қызметкердің кіруі';

  @override
  String get logActionAuthStaffLocked => 'Қызметкердің тіркелгісі бұғатталды';

  @override
  String get logActionIncidentsIncidentCreate => 'Инцидент тіркелді';

  @override
  String get logActionIncidentsIncidentRecordStep =>
      'Инцидент бойынша қадам жазылды';

  @override
  String get logActionIncidentsIncidentNotifyUsers =>
      'Пайдаланушыларға инцидент туралы хабарланды';

  @override
  String get logActionIncidentsIncidentClose => 'Инцидент жабылды';

  @override
  String get logActionLegalDocumentsVersionCreated => 'Құжат нұсқасы жасалды';

  @override
  String get logActionLegalDocumentsVersionTextUpdated =>
      'Құжат мәтіні сақталды';

  @override
  String get logActionLegalDocumentsVersionAnnounced =>
      'Құжат нұсқасы жарияланатыны хабарланды';

  @override
  String get logActionLegalDocumentsVersionPublished =>
      'Құжат нұсқасы жарияланды';

  @override
  String get logActionMediaPlacePhotoReserved => 'Орын фотосын жүктеу басталды';

  @override
  String get logActionMediaPlacePhotoCompleted => 'Орын фотосы жүктелді';

  @override
  String get logActionNotificationsStaffAlertMarkRead =>
      'Ескерту оқылды деп белгіленді';

  @override
  String get logActionNotificationsStaffPushTokenRegister =>
      'Браузер хабарламалары қосылды';

  @override
  String get logActionNotificationsStaffPushTokenDelete =>
      'Браузер хабарламалары өшірілді';

  @override
  String get logActionPlacesPlaceCreate => 'Орын қосылды';

  @override
  String get logActionPlacesPlaceUpdate => 'Орын өзгертілді';

  @override
  String get logActionPlacesPlaceArchive => 'Орын мұрағатқа жіберілді';

  @override
  String get logActionPlacesPlaceRestore => 'Орын қалпына келтірілді';

  @override
  String get logActionReportsCaseRegister => 'Өтініш тіркелді';

  @override
  String get logActionReportsCaseTriage => 'Өтініштің маңыздылығы белгіленді';

  @override
  String get logActionReportsCaseAssign => 'Өтінішке орындаушы тағайындалды';

  @override
  String get logActionReportsCaseReply => 'Өтініш бойынша жауап жіберілді';

  @override
  String get logActionReportsCaseAppealDecision =>
      'Апелляция бойынша шешім қабылданды';

  @override
  String get logActionReportsCaseRecordPoliceReport =>
      'Полицияға хабарлау тіркелді';

  @override
  String get logActionReportsAgeCheckResolve => 'Жасты тексеру аяқталды';

  @override
  String get logActionReportsInvitationFileResolve =>
      'Шақырулар бойынша іс шешілді';

  @override
  String get logActionReportsStopWordCreate => 'Тыйым салынған сөз қосылды';

  @override
  String get logActionReportsStopWordUpdate => 'Тыйым салынған сөз өзгертілді';

  @override
  String get logActionReportsStopWordArchive =>
      'Тыйым салынған сөз мұрағатқа жіберілді';

  @override
  String get logActionReportsModerationActionApplied =>
      'Автоматты модерация әрекеті';

  @override
  String get logActionReportsActionApproveEvent => 'Іс-шара мақұлданды';

  @override
  String get logActionReportsActionDeclineEvent => 'Іс-шара қабылданбады';

  @override
  String get logActionReportsActionHideContent => 'Мазмұн жасырылды';

  @override
  String get logActionReportsActionRemoveContent => 'Мазмұн жойылды';

  @override
  String get logActionReportsActionHideProfilePhoto =>
      'Профиль фотосы жасырылды';

  @override
  String get logActionReportsActionUnpublishEvent =>
      'Іс-шара жарияланымнан алынды';

  @override
  String get logActionReportsActionCancelEvent => 'Іс-шара тоқтатылды';

  @override
  String get logActionReportsActionWarn => 'Ескерту берілді';

  @override
  String get logActionReportsActionRestrict => 'Аккаунт мүмкіндіктері шектелді';

  @override
  String get logActionReportsActionSuspend => 'Аккаунт уақытша бұғатталды';

  @override
  String get logActionReportsActionBan => 'Аккаунт біржола бұғатталды';

  @override
  String get logActionReportsActionRestore => 'Қалпына келтірілді';

  @override
  String get logActionReportsActionLiftAutomatedDecision =>
      'Автоматты шешім алынып тасталды';

  @override
  String get logActionUsersAgeReviewDecided => 'Жас бойынша шешім қабылданды';

  @override
  String get logActionUsersCommercialBadgeSet =>
      'Коммерциялық белгі өзгертілді';

  @override
  String get logActionUsersDataSubjectRequestCreated =>
      'Деректер туралы сұрау тіркелді';

  @override
  String get logActionUsersDataSubjectRequestVerified =>
      'Сұрау бойынша жеке басы расталды';

  @override
  String get logActionUsersDataSubjectRequestExecuted =>
      'Деректер туралы сұрау орындалды';

  @override
  String get logActionUsersLegalHoldPlaced => 'Деректерді ұстап тұру орнатылды';

  @override
  String get logActionUsersLegalHoldReleased => 'Деректерді ұстап тұру алынды';

  @override
  String get logActionUsersStaffAccountCreated =>
      'Қызметкердің тіркелгісі жасалды';

  @override
  String get logActionUsersStaffAccountDisabled =>
      'Қызметкердің тіркелгісі өшірілді';

  @override
  String get logActionUsersStaffAccountEnabled =>
      'Қызметкердің тіркелгісі қосылды';

  @override
  String get logActionUsersStaffAccountRoleChanged =>
      'Қызметкердің рөлі өзгертілді';

  @override
  String get logActionUsersStaffAccountSessionsRevoked =>
      'Қызметкердің сеанстары аяқталды';

  @override
  String get logActionUsersStaffAccountSetupLinkReissued =>
      'Жаңа баптау сілтемесі берілді';

  @override
  String get logModuleAnalytics => 'Метрикалар';

  @override
  String get logModuleAppConfigs => 'Қолданба баптаулары';

  @override
  String get logModuleAttendances => 'Қатысу';

  @override
  String get logModuleAudits => 'Журналдар';

  @override
  String get logModuleAuth => 'Кіру';

  @override
  String get logModuleIncidents => 'Инциденттер';

  @override
  String get logModuleLegalDocuments => 'Заңды құжаттар';

  @override
  String get logModuleMedia => 'Файлдар';

  @override
  String get logModuleNotifications => 'Хабарламалар';

  @override
  String get logModulePlaces => 'Орындар';

  @override
  String get logModuleReports => 'Модерация';

  @override
  String get logModuleUsers => 'Пайдаланушылар';

  @override
  String get logObjectAgeReview => 'Жасты қарау';

  @override
  String get logObjectAnalyticsKzUserCounts => 'Пайдаланушылар саны';

  @override
  String get logObjectAnalyticsMetrics => 'Метрикалар';

  @override
  String get logObjectAppParameter => 'Сервер параметрі';

  @override
  String get logObjectAppVersion => 'Қолданба нұсқасы';

  @override
  String get logObjectAttendanceRecord => 'Қатысу жазбасы';

  @override
  String get logObjectAuditAccessLog => 'Қол жеткізу журналы';

  @override
  String get logObjectAuditEntry => 'Журнал жазбасы';

  @override
  String get logObjectCalendarDay => 'Күнтізбе күні';

  @override
  String get logObjectEvent => 'Іс-шара';

  @override
  String get logObjectIncident => 'Инцидент';

  @override
  String get logObjectLegalDocumentVersion => 'Құжат нұсқасы';

  @override
  String get logObjectMaintenanceWindow => 'Техникалық жұмыстар уақыты';

  @override
  String get logObjectMedia => 'Файл';

  @override
  String get logObjectModerationAction => 'Модерация әрекеті';

  @override
  String get logObjectPlace => 'Орын';

  @override
  String get logObjectReportCase => 'Өтініш';

  @override
  String get logObjectReportCaseGroup => 'Өтініштер тобы';

  @override
  String get logObjectStaffAccount => 'Қызметкердің тіркелгісі';

  @override
  String get logObjectStaffAlert => 'Қызметкерге ескерту';

  @override
  String get logObjectStaffPushToken => 'Браузер хабарламалары';

  @override
  String get logObjectStaffSession => 'Қызметкердің сеансы';

  @override
  String get logObjectStopWord => 'Тыйым салынған сөз';

  @override
  String get logObjectUser => 'Пайдаланушы';

  @override
  String get logOpenObject => 'Нысанды ашу';

  @override
  String get logOpenCase => 'Өтінішті ашу';
}
