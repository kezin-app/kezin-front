// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminComplianceLocalizationsKk extends AdminComplianceLocalizations {
  AdminComplianceLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get complianceBack => 'Артқа';

  @override
  String get complianceRetry => 'Қайталау';

  @override
  String get complianceRefresh => 'Жаңарту';

  @override
  String get complianceClose => 'Жабу';

  @override
  String get complianceLoading => 'Жүктелуде';

  @override
  String get complianceNone => 'Жоқ';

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
  String get actionLogColumnSession => 'Сессия';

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
      'Кодтың бір бөлігі, мысалы reports.case.';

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
  String get complianceEntryIncidents => 'Қауіпсіздік инциденттері';

  @override
  String get complianceEntryIncidentsDescription =>
      'Инцидентті тіркеп, уәкілетті органды хабардар ету уақытын қадағалаңыз.';

  @override
  String get incidentsTitle => 'Қауіпсіздік инциденттері';

  @override
  String get incidentsDescription =>
      'Дербес деректер инциденттері және уәкілетті органды хабардар ету мерзімі: анықталған сәттен бастап бір жұмыс күні.';

  @override
  String get incidentsTableLabel => 'Қауіпсіздік инциденттері';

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
  String incidentScreenTitle(String number) {
    return '$number инциденті';
  }

  @override
  String get incidentFactStatus => 'Мәртебесі';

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
}
