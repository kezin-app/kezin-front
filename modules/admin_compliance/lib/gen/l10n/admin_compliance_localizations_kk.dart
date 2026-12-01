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
}
