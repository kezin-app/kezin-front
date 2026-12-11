// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientEventsLocalizationsKk extends ClientEventsLocalizations {
  ClientEventsLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get eventPageTitle => 'Кездесу';

  @override
  String get eventPageLoadingTitle => 'Кездесу жүктелуде';

  @override
  String get eventPageLoadingDescription => 'Бір сәт.';

  @override
  String get eventPageNotFoundTitle => 'Кездесу табылмады';

  @override
  String get eventPageNotFoundDescription =>
      'Ол жойылған немесе енді қолжетімсіз болуы мүмкін.';

  @override
  String get eventPageBack => 'Артқа';

  @override
  String get eventPageRetry => 'Қайталау';

  @override
  String get eventPageErrorTitle => 'Кездесуді жүктеу мүмкін болмады';

  @override
  String get eventPageOfflineTitle => 'Байланыс жоқ';

  @override
  String get eventPageOfflineDescription =>
      'Интернетке қосылып, қайталап көріңіз.';

  @override
  String get eventPageRateLimitedTitle => 'Сұраныс тым көп';

  @override
  String get eventPageRateLimitedDescription =>
      'Бір минуттан кейін қайталаңыз.';

  @override
  String get eventPageEnded => 'Кездесу аяқталды';

  @override
  String get eventPageCancelled => 'Кездесу күшін жойды';

  @override
  String eventPageCancelledReason(String reason) {
    return 'Себебі: $reason';
  }

  @override
  String get eventPageAboutTitle => 'Кездесу туралы';

  @override
  String eventPageDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String eventPageTimeRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.Hm(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString – $endString';
  }

  @override
  String eventPageTimeStart(DateTime start) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString';
  }

  @override
  String eventPageParticipants(int participants, int capacity) {
    return '$capacity адамның $participants барады';
  }

  @override
  String eventPageSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count орын қалды',
      one: '$count орын қалды',
    );
    return '$_temp0';
  }

  @override
  String get eventPageFull => 'Орын жоқ';

  @override
  String get eventPageFullWaitlist => 'Орын жоқ · Күту тізімі';

  @override
  String eventPageLanguages(String languages) {
    return 'Тілдер: $languages';
  }

  @override
  String get eventPageLanguageRu => 'орыс';

  @override
  String get eventPageLanguageKk => 'қазақ';

  @override
  String get eventPageLanguageEn => 'ағылшын';

  @override
  String get eventPageLanguageOther => 'басқа';

  @override
  String eventPageSkillLevel(String level) {
    return 'Деңгей: $level';
  }

  @override
  String get eventPageSkillAny => 'кез келген';

  @override
  String get eventPageSkillBeginner => 'бастаушы';

  @override
  String get eventPageSkillIntermediate => 'орта';

  @override
  String get eventPageSkillAdvanced => 'жоғары';

  @override
  String eventPageEquipment(String equipment) {
    return 'Өзіңізбен алыңыз: $equipment';
  }

  @override
  String eventPageCostOutside(int amount, String covers) {
    return 'Kezin-нен тыс төлем: $amount ₸ — $covers';
  }

  @override
  String eventPageCostHowPaid(String howPaid) {
    return 'Қалай төлеу: $howPaid';
  }

  @override
  String get eventPageOrganizerTitle => 'Ұйымдастырушы';

  @override
  String eventPageOrganizerCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кездесу',
      one: '$count кездесу',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count қатысты',
      one: '$count қатысты',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttendance(String rate) {
    return 'Келу $rate';
  }

  @override
  String eventPageOrganizerAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get eventPageOrganizerAttendanceNone => '—';

  @override
  String get eventPageCommercial => 'Коммерциялық';

  @override
  String get eventPageWhereTitle => 'Қайда';

  @override
  String get eventPagePlaceTitle => 'Кездесу орны';

  @override
  String get eventPageMeetingPointTitle => 'Жиналу орны';

  @override
  String eventPageOrganizerNameRole(String name) {
    return '$name · кездесу авторы';
  }

  @override
  String eventPageMeetLabel(String address) {
    return 'Жиналу: $address';
  }

  @override
  String eventPageMeetLabelNote(String address, String note) {
    return 'Жиналу: $address ($note)';
  }

  @override
  String eventPageVisitLabel(String address) {
    return 'Іс-шара: $address';
  }

  @override
  String get eventPageRoute => 'Бағыт';

  @override
  String eventPagePlaceHoursOpen(String intervals) {
    return 'Ашық $intervals';
  }

  @override
  String get eventPagePlaceHoursClosed => 'Бұл күні жабық';

  @override
  String eventPagePlaceHoursAsOf(String hours, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$hours · $dateString бойынша';
  }

  @override
  String get eventPagePlaceHoursUnknown => 'Жұмыс уақыты көрсетілмеген';

  @override
  String get eventEditorTitle => 'Жаңа кездесу';

  @override
  String get eventEditorLoadingTitle => 'Редактор ашылуда';

  @override
  String get eventEditorContinueDraft => 'Жобаны жалғастыру';

  @override
  String get eventEditorNewEvent => 'Жаңа кездесу';

  @override
  String get eventEditorVisibilityPublic => 'Жария';

  @override
  String get eventEditorVisibilityPrivate => 'Жеке';

  @override
  String get eventEditorTitleLabel => 'Атауы';

  @override
  String get eventEditorDescriptionLabel => 'Сипаттама';

  @override
  String get eventEditorCategoryLabel => 'Санат';

  @override
  String get eventEditorCategoriesEmpty => 'Санаттар әзірге жоқ';

  @override
  String get eventEditorCategoriesFailed =>
      'Санаттар жүктелмеді. Енгізілгендер сақталды.';

  @override
  String get eventEditorStartTime => 'Басталу уақыты';

  @override
  String get eventEditorEndTime => 'Аяқталу уақыты';

  @override
  String get eventEditorTimezone => 'Алматы (UTC+5)';

  @override
  String get eventEditorCapacityLabel => 'Сыйымдылық';

  @override
  String get eventEditorCapacityHelper =>
      'Кемінде 2: сіз және кемінде бір қатысушы';

  @override
  String get eventEditorJoinPolicyLabel => 'Қатысушылар қалай жазылады';

  @override
  String get eventEditorJoinOpen => 'Ашық';

  @override
  String get eventEditorJoinApproval => 'Өтінім бойынша';

  @override
  String get eventEditorJoinOpenDescription => 'Орын барда бірден жазылады';

  @override
  String get eventEditorJoinApprovalDescription =>
      'Әр қатысушыны өзіңіз растайсыз';

  @override
  String get eventEditorSectionWhen => 'Қашан';

  @override
  String get eventEditorSectionWhere => 'Қайда';

  @override
  String get eventEditorSectionWho => 'Кім қосыла алады';

  @override
  String get eventEditorSectionExtra => 'Қосымша';

  @override
  String get eventEditorJoinAdjusted =>
      'Екі адамдық жария кездесулерде қатысушыны өзіңіз растайсыз. Кездесу жарияланар алдында тексеруден өтеді.';

  @override
  String get eventEditorLanguagesLabel => 'Кездесу тілдері';

  @override
  String get eventEditorLanguageRu => 'Русский';

  @override
  String get eventEditorLanguageKk => 'Қазақша';

  @override
  String get eventEditorLanguageEn => 'English';

  @override
  String get eventEditorLanguageOther => 'Басқа';

  @override
  String get eventEditorRestrictionCheckbox => 'Қатысуды шектеу';

  @override
  String get eventEditorRestrictionDescription =>
      '18 жастан бастап немесе тек әйелдерге / ерлерге — негіздемесімен';

  @override
  String get eventEditorAgeMinLabel => 'Ең төменгі жас';

  @override
  String get eventEditorAgeMaxLabel => 'Ең жоғарғы жас (міндетті емес)';

  @override
  String get eventEditorJustificationLabel => 'Шектеу неліктен';

  @override
  String get eventEditorJustificationPlaceholder => 'Тізімнен таңдаңыз';

  @override
  String get eventEditorJustificationComfort => 'Топтағы жайлылық пен сенім';

  @override
  String get eventEditorJustificationAge => 'Жасқа сай келетін іс-шара';

  @override
  String get eventEditorJustificationVenue => 'Орынның немесе заңның талабы';

  @override
  String get eventEditorSkillLabel => 'Дайындық деңгейі';

  @override
  String get eventEditorSkillPlaceholder => 'Көрсетілмеген';

  @override
  String get eventEditorSkillAny => 'Кез келген деңгей';

  @override
  String get eventEditorSkillBeginner => 'Бастапқы';

  @override
  String get eventEditorSkillIntermediate => 'Орташа';

  @override
  String get eventEditorSkillAdvanced => 'Жоғары';

  @override
  String get eventEditorEquipmentLabel => 'Жабдық';

  @override
  String get eventEditorEquipmentPlaceholder => 'Мысалы, кроссовка мен су';

  @override
  String eventEditorErrorLength(int min, int max) {
    return '$min таңбадан $max таңбаға дейін';
  }

  @override
  String get eventEditorErrorStartInPast => 'Бұл уақыт өтіп кетті';

  @override
  String get eventEditorErrorEndBeforeStart =>
      'Аяқталуы басталуынан кеш болуы керек';

  @override
  String get eventEditorErrorCapacity =>
      'Кемінде 2 қатысушы: сіз және тағы біреу';

  @override
  String get eventEditorErrorAgeBelowAdult => 'Ең азы — 18 жас';

  @override
  String get eventEditorErrorAgeRange =>
      'Ең жоғарғысы ең төменгісінен аз бола алмайды';

  @override
  String get eventEditorErrorJustification =>
      'Негіздемені таңдаңыз — онсыз жариялау мүмкін емес';

  @override
  String get eventEditorErrorRestrictionEmpty =>
      'Кім жазыла алатынын таңдаңыз немесе шектеуді алып тастаңыз';

  @override
  String get eventPlaceTitle => 'Кездесу орны';

  @override
  String get eventPlaceEnterAddress => 'Мекенжайды енгізу';

  @override
  String get eventPlaceSearchLabel => 'Орын атауы';

  @override
  String get eventPlaceFitsCategory => 'Санатыма сәйкес';

  @override
  String get eventPlaceGroupNature => 'Табиғат';

  @override
  String get eventPlaceGroupVenues => 'Орындар';

  @override
  String get eventPlaceEmptyTitle => 'Орындар табылмады';

  @override
  String get eventPlaceEmptyDescription =>
      'Басқа атауды көріңіз немесе мекенжайды енгізіңіз.';

  @override
  String get eventPlaceErrorTitle => 'Орындар жүктелмеді';

  @override
  String get eventPlaceErrorDescription => 'Мекенжайды қолмен енгізуге болады.';

  @override
  String get eventPlaceRetry => 'Қайталау';

  @override
  String eventPlaceUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кездесу',
      one: '1 кездесу',
      zero: 'Кездесулер әзірге жоқ',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceAllCategories => 'Барлығы';

  @override
  String get eventPlaceGroupNatureHint =>
      'Таулар, соқпақтар, саябақтар, көлдер';

  @override
  String get eventPlaceGroupVenuesHint => 'Кафе, антикафе, студиялар, залдар';

  @override
  String eventPlaceFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count орын табылды',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceNotInCatalog =>
      'Қажетті орынды таппадыңыз ба? «Мекенжайды енгізу» түймесін басыңыз — кездесуде орын карточкасы емес, мекенжай көрсетіледі.';

  @override
  String get eventPlaceEmptyCategoryDescription =>
      '«Барлығы» дегенді таңдаңыз немесе мекенжайды енгізіңіз.';

  @override
  String get eventPlaceCatalogErrorTitle => 'Орындар каталогы жүктелмеді';

  @override
  String get eventPlaceCatalogErrorDescription =>
      'Интернетті тексеріп, қайталаңыз. Мекенжайды төмендегі түйме арқылы қолмен енгізуге болады.';

  @override
  String eventPlaceMeetupsHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Мұнда $count кездесу',
      zero: 'Кездесулер әзірге жоқ',
    );
    return '$_temp0';
  }

  @override
  String get eventPlaceAddressTitle => 'Кездесу мекенжайы';

  @override
  String get eventPlacePopularTitle => 'Танымал орындар';

  @override
  String get eventPlaceBrowseEmptyDescription => 'Басқа атауды көріңіз.';

  @override
  String get eventPlaceBrowseEmptyCategoryDescription =>
      '«Барлығы» немесе басқа санатты таңдаңыз.';

  @override
  String get eventPlaceBrowseErrorDescription =>
      'Интернетті тексеріп, қайталаңыз.';

  @override
  String eventPlaceHoursOpen(String hours) {
    return 'Ашық $hours';
  }

  @override
  String get eventPlaceClosedOnDate => 'Бұл күні жабық';

  @override
  String get eventPlaceHoursUnknown => 'Жұмыс уақыты көрсетілмеген';

  @override
  String eventPlaceAsOf(String date) {
    return '$date жағдайы бойынша';
  }

  @override
  String get eventPlacePassRequired => 'Рұқсатнама қажет';

  @override
  String get eventPlaceDetailTitle => 'Орын';

  @override
  String get eventPlaceChoose => 'Осы орынды таңдау';

  @override
  String get eventPlaceAccessRules => 'Кіру ережелері';

  @override
  String get eventPlaceSeason => 'Маусым';

  @override
  String get eventPlaceEntry => 'Кіру';

  @override
  String get eventPlacePass => 'Рұқсатнама';

  @override
  String get eventPlacePassNeeded => 'Қажет';

  @override
  String get eventPlacePassNotNeeded => 'Қажет емес';

  @override
  String get eventPlaceCreateHere => 'Осында кездесу құру';

  @override
  String get eventPlaceEventsTitle => 'Осындағы жақын арадағы кездесулер';

  @override
  String get eventPlaceEventWaitlist => 'Күту тізімі';

  @override
  String eventPlaceEventWaitlistPosition(int position) {
    return 'Күту тізімі: №$position';
  }

  @override
  String eventPlaceEventOrganizerStats(int count, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кездесу',
      one: '$count кездесу',
    );
    return '$_temp0 · келу $rate';
  }

  @override
  String get eventPlacePageErrorTitle => 'Орын жүктелмеді';

  @override
  String get eventPlacePageErrorDescription =>
      'Сәл кейінірек қайталап көріңіз.';

  @override
  String get eventPlaceHowToGet => 'Қалай жетуге болады';

  @override
  String get eventPlaceTips => 'Кеңестер';

  @override
  String get eventPlaceWeeklyHours => 'Жұмыс уақыты';

  @override
  String get eventPlaceDayClosed => 'Жабық';

  @override
  String get eventPlaceClosedAtTime => 'Бұл уақытта орын жабық';

  @override
  String get eventPlaceAddressLabel => 'Мекенжай';

  @override
  String get eventPlaceAddressHint => 'Көше, үй немесе бағдар';

  @override
  String get eventPlaceAddressNoResults => 'Мекенжайлар табылмады';

  @override
  String get eventPlaceAddressUnavailableTitle => 'Мекенжай іздеу қолжетімсіз';

  @override
  String get eventPlaceAddressUnavailableDescription =>
      'Мекенжайды өзіңіз енгізгендей сақтауға болады.';

  @override
  String get eventPlaceUseTyped => 'Осы мекенжайды қолдану';

  @override
  String get eventEditorLocationNoPoint => 'Картадағы нүкте әлі қойылмаған';

  @override
  String get eventEditorMeetingPointLabel => 'Жиналу орны';

  @override
  String get eventEditorPhotosLabel => 'Фото';

  @override
  String get eventEditorPhotosAdd => 'Фото қосу';

  @override
  String get eventEditorPhotosAltLabel => 'Фото сипаттамасы';

  @override
  String get eventEditorPhotosAltHelper =>
      'Міндетті емес · барлық фотоға бір сипаттама';

  @override
  String get eventEditorPhotoRemove => 'Фотоны алып тастау';

  @override
  String get eventEditorPhotoTooLarge => 'Файл 10 МБ-тан үлкен';

  @override
  String get eventEditorPhotoUnsupported => 'Тек JPEG, PNG және HEIC жарайды';

  @override
  String get eventEditorPhotoUnreadable => 'Фото жарамады және қосылмайды';

  @override
  String get eventEditorPublish => 'Жариялау';

  @override
  String get eventEditorRestrictedTitle => 'Қазір кездесу жариялау мүмкін емес';

  @override
  String get eventEditorRestrictedDescription =>
      'Аккаунтыңызда кездесу ұйымдастыру шектелген. Жоба сақталды.';

  @override
  String get eventEditorRestrictedAppeal => 'Шағымдану';

  @override
  String get eventEditorRestrictedClose => 'Жабу';

  @override
  String get eventEditorProhibitedTitle => 'P19 ережесі';

  @override
  String get eventEditorProhibitedDescription =>
      'Kezin танысуға және интимдік мақсаттағы кездесулерге арналмаған. Жалғастыру үшін сипаттаманы өзгертіңіз.';

  @override
  String get eventEditorPhotoInvalid =>
      'Фото жарамады. Оны алып тастап, қайта қосыңыз.';

  @override
  String get eventEditorErrorPointMissing =>
      'Картадағы нүктені қою үшін іздеуден мекенжайды таңдаңыз';

  @override
  String get eventPageUnderReview => 'Қарауда';

  @override
  String get eventPageReturnedToDraft => 'Жобаға қайтарылды';

  @override
  String eventPageReturnReason(String reason) {
    return 'Себебі: $reason';
  }

  @override
  String get eventActionJoin => 'Қосылу';

  @override
  String get eventActionJoinWaitlist => 'Күту тізіміне қосылу';

  @override
  String get eventActionFullHint =>
      'Бос орын жоқ. Күту тізіміне қосылуға болады.';

  @override
  String get eventActionGoing => 'Сіз барасыз';

  @override
  String get eventActionRequested => 'Сұраныс жіберілді';

  @override
  String get eventActionWaitlisted => 'Сіз күту тізіміндесіз';

  @override
  String eventActionWaitlistedPosition(int position) {
    return 'Сіз күту тізіміндесіз, орыныңыз $position';
  }

  @override
  String get eventActionRestricted =>
      'Бұл іс-шара сіздің профиліңізге қолжетімсіз.';

  @override
  String eventActionRestrictedWith(String restriction) {
    return 'Бұл іс-шара сіздің профиліңізге қолжетімсіз: $restriction';
  }

  @override
  String eventActionRestrictionNotice(String reason) {
    return 'Бұл іс-шараға қатысу үшін Ұйымдастырушының келісімі қажет. $reason';
  }

  @override
  String get eventActionAppeal => 'Шағымдану';

  @override
  String get eventActionGenderTitle => 'Қай жынысты көрсету керек?';

  @override
  String get eventActionGenderDescription =>
      'Бұл іс-шара бір жынысқа арналған. Жауабыңыз жеке болып қалады және ешкімге көрсетілмейді.';

  @override
  String get eventActionGenderFemale => 'Әйел';

  @override
  String get eventActionGenderMale => 'Ер';

  @override
  String get eventActionRetry => 'Қайталау';

  @override
  String get eventActionErrorFull =>
      'Орындар жаңа ғана таусылды. Күту тізіміне қосылуға болады.';

  @override
  String get eventActionErrorRestriction =>
      'Сіз бұл іс-шараның шектеуіне сәйкес келмейсіз.';

  @override
  String get eventActionErrorNotJoinable =>
      'Қазір іс-шараға қосылу мүмкін емес.';

  @override
  String get eventActionErrorConfirmationWindow =>
      'Қатысуды тек басталуға дейінгі соңғы 24 сағатта растауға болады.';

  @override
  String get eventActionErrorOrganizer => 'Бұл іс-шараны сіз ұйымдастырасыз.';

  @override
  String get eventActionErrorJoinRight =>
      'Бұл жеке іс-шара. Шақыру немесе оның сілтемесі қажет.';

  @override
  String get eventActionErrorGate =>
      'Қосылу үшін телефон мен келісім қадамдарын аяқтаңыз.';

  @override
  String get eventActionErrorStateChanged =>
      'Мәртебеңіз өзгерді. Бет жаңартылды.';

  @override
  String get eventActionErrorUnavailable => 'Бұл іс-шара қолжетімсіз.';

  @override
  String get eventActionErrorGeneric =>
      'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get eventActionErrorOffline => 'Байланыс жоқ. Ештеңе жіберілмеді.';

  @override
  String get pendingJoinLabel => 'іс-шараға қосылу';

  @override
  String get pendingJoinFullTitle =>
      'Орындар қалмады. Күту тізіміне қосылу керек пе?';

  @override
  String get pendingJoinFullConfirm => 'Күту тізіміне қосылу';

  @override
  String get pendingJoinFullCancel => 'Қазір емес';

  @override
  String get eventActionCancelRequest => 'Сұранысты болдырмау';

  @override
  String get eventEditTitle => 'Кездесуді өзгерту';

  @override
  String get eventEditorSave => 'Сақтау';

  @override
  String get eventEditorSaved => 'Сақталды';

  @override
  String get eventEditorSavedHidden =>
      'Сақталды. Модератор жаңа мәтінді тексергенше кездесу жасырылды.';

  @override
  String get eventEditNoticeTitle => 'Өзгерістерді сақтау керек пе?';

  @override
  String eventEditNoticeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count қатысушы мен күту тізіміндегілер өзгерістер туралы хабарлама алады.',
      zero: 'Жазылғандар мен күту тізіміндегілер өзгерістер туралы хабарлама алады.',
    );
    return '$_temp0 Растаулар жойылады, 24 сағат бойы салдарсыз шығуға болады.';
  }

  @override
  String get eventEditNoticeConfirm => 'Сақтап, хабарлау';

  @override
  String get eventEditErrorCapacity =>
      'Орын саны жазылғандар санынан аз бола алмайды.';

  @override
  String get eventEditErrorRestriction =>
      'Қатысушылар болғанда шектеу қосуға болмайды. Кездесуді болдырмай, қайта жасаңыз.';

  @override
  String get eventEditErrorNotEditable =>
      'Бұл кездесуді енді өзгертуге болмайды.';

  @override
  String get eventEditLoadErrorTitle => 'Кездесу жүктелмеді';

  @override
  String get eventEditLoadRetry => 'Қайталау';

  @override
  String get eventActionsButton => 'Әрекеттер';

  @override
  String get eventActionsTitle => 'Әрекеттер';

  @override
  String get eventActionEdit => 'Өзгерту';

  @override
  String get eventPageHidden => 'Қарауға дейін жасырылған';

  @override
  String get eventActionLeaveWaitlist => 'Күту тізімінен шығу';

  @override
  String get eventActionConfirm => 'Мен барамын';

  @override
  String get eventActionReconfirm => 'Қайта растау: мен барамын';

  @override
  String get eventActionReconfirmHint =>
      'Ұйымдастырушы күнді, уақытты немесе орынды өзгертті. Қайта растаңыз.';

  @override
  String get eventActionGoingConfirmed => 'Сіз барасыз, қатысу расталды';

  @override
  String get eventActionConfirmPromptTitle => 'Сіз келесіз бе?';

  @override
  String get eventActionConfirmPromptDescription =>
      'Іс-шара 24 сағат ішінде басталады. Ұйымдастырушыға барарыңызды хабарлаңыз.';

  @override
  String get eventActionConfirmLater => 'Кейінірек';

  @override
  String get eventActionLeave => 'Шығу';

  @override
  String get eventLeaveTitle => 'Іс-шарадан шығу керек пе?';

  @override
  String get eventLeaveSeatFreed => 'Орныңыз басқа адамға беріледі.';

  @override
  String get eventLeaveLateWithdrawal =>
      'Іс-шараға 2 сағаттан аз қалды. Қазір шығу жеке түрде кеш бас тарту ретінде жазылады.';

  @override
  String get eventLeaveNoImpact =>
      'Ұйымдастырушы іс-шараны жақында өзгертті, сондықтан шығу тарихыңызға әсер етпейді.';

  @override
  String get eventLeavePrivateNote =>
      'Мекенжай, қатысушылар тізімі және чат сізге бірден қолжетімсіз болады.';

  @override
  String get eventLeaveConfirm => 'Шығу';

  @override
  String get eventLeaveCancel => 'Қалу';

  @override
  String get eventPageChatEntry => 'Чат';

  @override
  String get privateLinkTitle => 'Шақыру сілтемесі';

  @override
  String get privateLinkLoadErrorTitle => 'Сілтемені жүктеу мүмкін болмады';

  @override
  String get privateLinkLoadErrorDescription =>
      'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get privateLinkRetry => 'Қайталау';

  @override
  String get privateLinkEmptyTitle => 'Шақыру сілтемесі әлі жоқ';

  @override
  String get privateLinkEmptyDescription =>
      'Сілтеме жасап, шақырғыңыз келетін адамдарға жіберіңіз. Ол кездесу басталғанға дейін жұмыс істейді.';

  @override
  String get privateLinkCreate => 'Сілтеме жасау';

  @override
  String privateLinkValidUntil(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString дейін жарамды';
  }

  @override
  String privateLinkUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ол арқылы $count адам қосылды',
      zero: 'Ол арқылы әлі ешкім қосылмады',
    );
    return '$_temp0';
  }

  @override
  String privateLinkUsesOf(int count, int max) {
    return '$max орыннан $count қолданылды';
  }

  @override
  String get privateLinkShare => 'Сілтемемен бөлісу';

  @override
  String get privateLinkCopy => 'Сілтемені көшіру';

  @override
  String get privateLinkCopied => 'Көшірілді';

  @override
  String get privateLinkExpiryLabel => 'Аяқталу күні';

  @override
  String get privateLinkExpiryHelper =>
      'Міндетті емес. Кездесу басталған соң сілтеме қалай болса да жұмыс істемейді.';

  @override
  String get privateLinkPickerConfirm => 'Дайын';

  @override
  String get privateLinkMaxUsesLabel => 'Қосылу саны';

  @override
  String get privateLinkMaxUsesHelper => '0 шектеусіз дегенді білдіреді.';

  @override
  String get privateLinkSaveLimits => 'Шектеулерді сақтау';

  @override
  String get privateLinkRegenerate => 'Жаңа сілтеме жасау';

  @override
  String get privateLinkRegenerateTitle => 'Жаңа сілтеме жасау керек пе?';

  @override
  String get privateLinkRegenerateDescription =>
      'Ескі сілтеме дереу жұмыс істемей қалады.';

  @override
  String get privateLinkRevoke => 'Сілтемені қайтарып алу';

  @override
  String get privateLinkRevokeTitle => 'Сілтемені қайтарып алу керек пе?';

  @override
  String get privateLinkRevokeDescription =>
      'Сілтеме дереу жұмыс істемей қалады. Кейін жаңасын жасауға болады.';

  @override
  String get privateLinkCancel => 'Бас тарту';

  @override
  String get privateLinkErrorExpiry =>
      'Аяқталу күні болашақта және кездесу басталғанға дейін болуы керек.';

  @override
  String get privateLinkErrorMaxUses =>
      'Шектеу қосылып қойған адамдар санынан аз болмауы керек.';

  @override
  String get privateLinkErrorStarted =>
      'Кездесу басталды, сілтемені енді өзгертуге болмайды.';

  @override
  String get privateLinkErrorOffline => 'Байланыс жоқ. Қайталап көріңіз.';

  @override
  String get privateLinkErrorGeneric =>
      'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get eventCancelAction => 'Кездесуді бас тарту';

  @override
  String get eventCancelTitle => 'Кездесуді бас тартасыз ба?';

  @override
  String get eventCancelDescription =>
      'Себебін таңдаңыз. Қосылғандар мен күтушілерге хабарланады. Ешкім қосылмаса немесе сізден басқа ешкім растамаса, бас тарту беделіңізге есептелмейді.';

  @override
  String get eventCancelReasonWeather => 'Ауа райы немесе форс-мажор';

  @override
  String get eventCancelReasonNotEnough => 'Қатысушылар жеткіліксіз';

  @override
  String get eventCancelReasonCannotAttend => 'Мен келе алмаймын';

  @override
  String get eventCancelReasonVenue => 'Орын қолжетімсіз';

  @override
  String get eventCancelReasonOther => 'Басқа';

  @override
  String get eventCancelTextLabel => 'Толығырақ жазыңыз';

  @override
  String get eventCancelSubmit => 'Кездесуді бас тарту';

  @override
  String get eventCancelKeep => 'Кездесуді қалдыру';

  @override
  String get eventCancelDone => 'Кездесу бас тартылды';

  @override
  String get eventCancelNotCounted =>
      'Кездесу бас тартылды. Бұл беделіңізге есептелмейді.';

  @override
  String get eventCancelNotCancellable =>
      'Бұл кездесуден енді бас тартуға болмайды.';

  @override
  String get eventMembersTitle => 'Қатысушылар';

  @override
  String get eventMembersOrganizer => 'Ұйымдастырушы';

  @override
  String get eventMembersLoading => 'Қатысушылар жүктелуде';

  @override
  String get eventMembersShowMore => 'Тағы көрсету';

  @override
  String get eventShare => 'Бөлісу';

  @override
  String get eventShareAskOrganizer => 'Ұйымдастырушыдан шақыру сұраңыз';

  @override
  String get eventShareNoLinkTitle => 'Шақыру сілтемесі әлі жоқ';

  @override
  String get eventShareNoLinkDescription =>
      'Осы жабық кездесумен бөлісу үшін сілтеме жасаңыз.';

  @override
  String get eventShareCreateLink => 'Сілтеме жасау';

  @override
  String get eventActionShowQr => 'QR көрсету';

  @override
  String get eventActionQrWindow =>
      'QR-код бастаудан 1 сағат бұрын басталып, аяқталғаннан кейін 2 сағатқа дейін жарамды.';

  @override
  String get eventSaveAdd => 'Іс-шараны сақтау';

  @override
  String get eventSaveRemove => 'Сақталғандардан алып тастау';

  @override
  String get eventSaveFailedAdd =>
      'Іс-шараны сақтау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get eventSaveFailedRemove =>
      'Іс-шараны сақталғандардан алып тастау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get pendingSaveLabel => 'іс-шараны сақтау';

  @override
  String get eventActionDuplicate => 'Көшірме жасау';

  @override
  String get eventPageMenu => 'Тағы';

  @override
  String get eventPageReport => 'Шағымдану';

  @override
  String get eventPageReportPhoto => 'Фотоға шағымдану';

  @override
  String get privateInviteTitle => 'Жабық кездесу';

  @override
  String get privateInvitePrivate => 'Жабық';

  @override
  String privateInviteWhen(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString';
  }

  @override
  String privateInviteOrganizer(String name) {
    return 'Ұйымдастырушы: $name';
  }

  @override
  String get privateInviteHidden =>
      'Орын мен қатысушылар қосылғаннан кейін көрінеді.';

  @override
  String get privateInviteJoin => 'Қосылу';

  @override
  String get privateInviteInvalidTitle => 'Шақыру енді жарамсыз';

  @override
  String get privateInviteInvalidDescription =>
      'Ұйымдастырушыдан жаңа сілтеме сұраңыз.';

  @override
  String get privateInviteCancelledTitle => 'Кездесу бас тартылды';

  @override
  String get privateInviteCancelledDescription =>
      'Ұйымдастырушы бұл кездесуді өшірді.';

  @override
  String get pendingJoinPrivateLabel => 'жабық кездесуге қосылу';

  @override
  String get eventOrganizerTitle => 'Қатысушылар';

  @override
  String get eventOrganizerButton => 'Қатысушылар';

  @override
  String get eventRequestsEmpty => 'Шешуге өтініштер жоқ';

  @override
  String get eventRequestsApprove => 'Мақұлдау';

  @override
  String get eventRequestsDecline => 'Қабылдамау';

  @override
  String eventRequestsApproved(String name) {
    return '$name: өтініш мақұлданды';
  }

  @override
  String eventRequestsApprovedWaitlist(String name) {
    return '$name: өтініш мақұлданды, күту тізімінің басында';
  }

  @override
  String eventRequestsDeclined(String name) {
    return '$name: өтініш қабылданбады';
  }

  @override
  String get eventRequestsClosed =>
      'Кездесу басталды немесе бас тартылды, өтініштер бойынша шешім енді қабылданбайды.';

  @override
  String get eventRequestsLoadError => 'Өтініштер жүктелмеді';

  @override
  String get eventRequestsRetry => 'Қайталау';

  @override
  String get eventActionScanQr => 'QR-кодты сканерлеу';

  @override
  String get eventInvite => 'Шақыру';

  @override
  String get inviteTitle => 'Адамдарды шақыру';

  @override
  String get inviteSearchLabel => 'Аты';

  @override
  String get inviteSearchPlaceholder => 'Көрсетілетін аты бойынша іздеу';

  @override
  String get inviteSearchHelper => 'Тек көрсетілетін ат бойынша ізделеді.';

  @override
  String get inviteNobodyFound => 'Ешкім табылмады';

  @override
  String get inviteAlreadyGoing => 'Қатысып жүр';

  @override
  String get inviteAlreadyInvited => 'Шақырылды';

  @override
  String get inviteSend => 'Шақыруларды жіберу';

  @override
  String inviteSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шақыру жіберу',
    );
    return '$_temp0';
  }

  @override
  String get inviteSent => 'Шақырулар жіберілді';

  @override
  String inviteRemaining(int count, int limit) {
    return 'Бүгін тағы $count жіберуге болады (күніне $limit дейін).';
  }

  @override
  String inviteNoneLeft(int limit) {
    return 'Бүгінгі $limit шақыруды түгел жібердіңіз. Ертең қайталап көріңіз.';
  }

  @override
  String inviteLimitReached(int limit) {
    return 'Күніне $limit шақыруға дейін.';
  }

  @override
  String get inviteRestricted => 'Шақыру уақытша тоқтатылды';

  @override
  String inviteRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString дейін';
  }

  @override
  String get inviteErrorCooldown => 'Шақыру әзірге тоқтатылған.';

  @override
  String get inviteErrorLimit => 'Күндік шақыру лимиті таусылды.';

  @override
  String eventRosterCounts(int confirmed, int unconfirmed) {
    return '$confirmed растады · $unconfirmed растамады';
  }

  @override
  String get eventRosterEmpty => 'Әзірге ешкім қосылған жоқ';

  @override
  String get eventRosterConfirmedCaption => 'Растады';

  @override
  String get eventRosterUnconfirmedCaption => 'Расталмаған';

  @override
  String get eventRosterLoadError => 'Тізім жүктелмеді';

  @override
  String get eventRosterRetry => 'Қайталау';

  @override
  String get eventReleaseAction => 'Расталмаған орындарды босату';

  @override
  String get eventReleaseTitle => 'Расталмаған орындарды босатасыз ба?';

  @override
  String get eventReleaseDescription =>
      'Қатысуын растамағандар кездесуден шығады, орындар күту тізіміндегілерге кезекпен беріледі. Оларға орын босатылғаны туралы хабарланады.';

  @override
  String get eventReleaseConfirm => 'Босату';

  @override
  String get eventReleaseCancel => 'Қалдыру';

  @override
  String eventReleaseDone(int released) {
    String _temp0 = intl.Intl.pluralLogic(
      released,
      locale: localeName,
      other: '$released орын босатылды',
      one: '1 орын босатылды',
      zero: 'Ешкім босатылған жоқ',
    );
    return '$_temp0';
  }

  @override
  String get eventReleaseNotYet =>
      'Босату басталуына 2 сағат қалғанда ашылады.';

  @override
  String get eventWaitlistEmpty => 'Күту тізімі бос';

  @override
  String get eventWaitlistPromote => 'Қатысушыларға ауыстыру';

  @override
  String eventWaitlistPromoteTitle(String name) {
    return '$name қатысушыларға ауыстырылсын ба?';
  }

  @override
  String get eventWaitlistPromoteDescription =>
      'Адам кезектен тыс орын алады және бұл туралы хабарланады.';

  @override
  String eventWaitlistPromoted(String name) {
    return '$name енді қатысады';
  }

  @override
  String get eventWaitlistFull => 'Адамды ауыстыруға бос орын жоқ.';

  @override
  String get eventWaitlistClosed =>
      'Кездесу басталды, енді ауыстыруға болмайды.';

  @override
  String invitationFrom(String name) {
    return '$name сізді шақырады';
  }

  @override
  String get invitationDecline => 'Бас тарту';

  @override
  String get invitationReport => 'Шағымдану';

  @override
  String invitationReported(String number) {
    return 'Шағым жіберілді. Өтініш $number';
  }

  @override
  String get invitationBlockSender => 'Бұғаттау';

  @override
  String get invitationGone => 'Бұл шақыру енді жарамсыз.';

  @override
  String eventPageChatEntryUnread(String count) {
    return 'Чат · $count';
  }

  @override
  String get eventCalendarAdd => 'Күнтізбеге қосу';

  @override
  String get eventCalendarAdded => 'Күнтізбеге қосылды';

  @override
  String get eventCalendarNotAdded =>
      'Кездесу күнтізбеге қосылмады. Kezin-де күнтізбеге рұқсат болмаса, оны телефон баптауларында беріңіз.';

  @override
  String get eventActionCheckOff => 'Кім болды';

  @override
  String eventAttendanceMarked(int marked, int total) {
    return 'Белгіленді: $marked / $total';
  }

  @override
  String eventAttendanceCame(int came, int total) {
    return 'Келгендер: $came / $total';
  }

  @override
  String get eventAttendanceNotRecorded => 'Қатысу белгіленбеген';

  @override
  String get eventEditorCancel => 'Болдырмау';

  @override
  String get eventEditorDone => 'Дайын';

  @override
  String get eventEditorAdd => 'Қосу';

  @override
  String get eventEditorChange => 'Өзгерту';

  @override
  String eventEditorEditBlock(String block) {
    return 'Өзгерту: $block';
  }

  @override
  String eventEditorAddBlock(String block) {
    return 'Қосу: $block';
  }

  @override
  String eventEditorRemaining(int count) {
    return 'Толтыру қалды: $count';
  }

  @override
  String eventEditorErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Бетте $count қате бар',
    );
    return '$_temp0';
  }

  @override
  String get eventEditorErrorsMessage =>
      'Төмендегі блоктарды түзетіңіз — жоба сақталды.';

  @override
  String get eventEditorDraftOfferTitle => 'Жобаны жалғастырасыз ба?';

  @override
  String eventEditorDraftOfferSummary(String title, String savedAt) {
    return '«$title» · $savedAt сақталды. Жалғастыруға немесе жаңа кездесу бастауға болады.';
  }

  @override
  String get eventEditorDraftOfferHint =>
      'Жалғастыруға немесе жаңа кездесу бастауға болады.';

  @override
  String get eventEditorDraftRestored => 'Жоба қалпына келтірілді';

  @override
  String get eventEditorStartOver => 'Қайта бастау';

  @override
  String get eventEditorDeleteDraftTitle => 'Жобаны жою керек пе?';

  @override
  String get eventEditorDeleteDraftDescription =>
      'Жоба мен қосылған фотолар жойылады — оларды қалпына келтіру мүмкін емес. Жарияланған кездесулерге әсер етпейді.';

  @override
  String get eventEditorDeleteDraftConfirm => 'Жобаны жою';

  @override
  String get eventEditorOfflineTitle => 'Желі жоқ';

  @override
  String get eventEditorOfflineMessage =>
      'Жоба құрылғыда сақталады және интернет пайда болғанда жіберіледі. Әзірге жариялау мүмкін емес.';

  @override
  String get eventEditorPublishFailed =>
      'Жариялау мүмкін болмады. Жоба сақталды';

  @override
  String get eventEditorSaveFailed => 'Өзгерістерді сақтау мүмкін болмады';

  @override
  String get eventEditorProhibitedOpenRule => 'Ережені ашу';

  @override
  String get eventEditorReviewTitle => 'Бұл кездесу тексеруден өтеді';

  @override
  String get eventEditorReviewMessage =>
      'Екі адамға арналған және жынысы бойынша шектелген кездесулерді жарияланар алдында модератор әрдайым тексереді — әдетте 2 сағатқа дейін.';

  @override
  String get eventEditorDuplicatedTitle =>
      'Күндерден басқасының бәрі көшірілді';

  @override
  String get eventEditorDuplicatedMessage =>
      'Қатысушылар, чат және жазбалар көшірілмейді. Жаңа күн мен уақытты көрсетіңіз.';

  @override
  String get eventEditorPublishedTitle => 'Кездесу жарияланды';

  @override
  String get eventEditorPublishedPrivate =>
      'Жеке кездесу сілтеме арқылы көрінеді. Шақырғыңыз келетін адамдармен бөлісіңіз.';

  @override
  String get eventEditorPublishedPublic =>
      'Кездесу таспада және іздеуде көрінеді.';

  @override
  String get eventEditorOpenEvent => 'Кездесуді ашу';

  @override
  String get eventEditorShare => 'Бөлісу';

  @override
  String get eventEditorUnderReviewTitle => 'Тексеруге жіберілді';

  @override
  String get eventEditorUnderReviewMessage =>
      'Шешім әдетте 2 сағатқа дейін (09:00–23:00), ең көбі 24 сағат алады. Кездесу таспада пайда болғанда хабарлама жібереміз.';

  @override
  String get eventEditorToEvent => 'Кездесуге өту';

  @override
  String get eventEditorToHome => 'Басты бетке';

  @override
  String eventEditorSavedNotified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сақталды. $count адамға хабарланды',
    );
    return '$_temp0';
  }

  @override
  String get eventEditLateTitle => 'Басталуына 2 сағаттан аз қалды';

  @override
  String get eventEditLateDescription =>
      'Қатысушылар қатысуын растап қойған. Өзгерістен кейін олардың жартысы бас тартса, түзету кездесуді болдырмау ретінде есептеледі.';

  @override
  String get eventEditLateConfirm => 'Бәрібір сақтау';

  @override
  String get eventEditCapacityTitle => 'Сыйымдылықты азайтуға болмайды';

  @override
  String eventEditCapacityMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Қазір $count адам жазылған. $count немесе одан көп көрсетіңіз.',
    );
    return '$_temp0';
  }

  @override
  String eventEditorErrorCapacityJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count адам жазылған — $count-ден кем емес',
    );
    return '$_temp0';
  }

  @override
  String get eventEditRestrictionLockedLabel => 'Шектеу';

  @override
  String get eventEditRestrictionLockedValue => 'Шектеусіз';

  @override
  String get eventEditRestrictionLockedHelper =>
      'Қатысушылар жазылғаннан кейін қосуға болмайды. Кездесуді болдырмай, жаңасын жасаңыз.';

  @override
  String get eventEditorTitlePlaceholder => 'Кездесу атауы';

  @override
  String get eventEditorCategoryMissing => 'Санат таңдалмаған';

  @override
  String get eventEditorTypeMissing => 'Түрі таңдалмаған';

  @override
  String eventEditorErrorMin(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'Кемінде $min таңба',
    );
    return '$_temp0';
  }

  @override
  String get eventEditorErrorCategory => 'Санатты таңдаңыз';

  @override
  String get eventEditorErrorType => 'Түрін таңдаңыз';

  @override
  String get eventEditorTypeLocked =>
      'Жарияланғаннан кейін кездесу түрін өзгертуге болмайды';

  @override
  String get eventEditorWhenPlaceholder => 'Қашан кездесеміз';

  @override
  String get eventEditorWherePlaceholder => 'Қайда кездесеміз';

  @override
  String get eventEditorPeoplePlaceholder => 'Неше адам және қалай жазылады';

  @override
  String get eventEditorExtrasPlaceholder => 'Шектеу, деңгей, жабдық';

  @override
  String get eventEditorErrorWhen => 'Күн мен уақытты көрсетіңіз';

  @override
  String get eventEditorErrorWhere =>
      'Орынды таңдаңыз немесе мекенжайды енгізіңіз';

  @override
  String eventEditorWhenValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String eventEditorPeopleValue(int count, String policy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count адамға дейін',
    );
    return '$_temp0 · $policy';
  }

  @override
  String get eventEditorPolicyOpenShort => 'жазылу ашық';

  @override
  String get eventEditorPolicyApprovalShort => 'өтінім бойынша жазылу';

  @override
  String eventEditorExtrasEquipment(String equipment) {
    return 'Жабдық: $equipment';
  }

  @override
  String eventEditorExtrasRestriction(String restriction) {
    return 'Шектеу: $restriction';
  }

  @override
  String eventEditorExtrasCost(int amount) {
    return 'Kezin-нен тыс шығындар: $amount ₸';
  }

  @override
  String get eventEditorAboutPlaceholder =>
      'Не істейтініңізді және кездесу кімге лайық екенін айтыңыз';

  @override
  String get eventEditorPhotosOptional => 'Міндетті емес · 5 фотоға дейін';

  @override
  String get eventEditorPhotosPrompt => 'Кездесу фотосын қосыңыз';

  @override
  String get eventEditorPhotosChoose => 'Фото таңдау';

  @override
  String get eventEditorPhotosRequirements =>
      '5 фотоға дейін · JPEG, PNG, HEIC · 10 МБ-қа дейін';

  @override
  String get eventEditorSheetHeaderTitle => 'Атауы мен түрі';

  @override
  String get eventEditorTypeLabel => 'Кездесу түрі';

  @override
  String get eventEditorErrorTypeSheet => 'Кездесу түрін таңдаңыз';

  @override
  String get eventEditorTypeLockedSheet =>
      'Жарияланғаннан кейін өзгертуге болмайды';

  @override
  String get eventEditorCategoryMore => 'Тағы';

  @override
  String get eventEditorStart => 'Басталуы';

  @override
  String get eventEditorEnd => 'Аяқталуы';

  @override
  String get eventEditorDateLabel => 'Күні';

  @override
  String get eventEditorTimeLabel => 'Уақыты';

  @override
  String get eventEditorDatePlaceholder => 'КК.АА';

  @override
  String get eventEditorTimePlaceholder => 'СС:ММ';

  @override
  String get eventEditorDateExample => 'Мысалы, 14.12';

  @override
  String get eventEditorEndAfterStart => 'Басталуынан кейін қойылады';

  @override
  String get eventEditorSameDay => 'Сол күні';

  @override
  String eventEditorToday(String date) {
    return 'Бүгін, $date';
  }

  @override
  String get eventEditorWhenCaption =>
      'Алматы уақыты · күн мен уақытты пернетақтадан енгізуге немесе белгіше арқылы таңдауға болады';

  @override
  String get eventEditorSoonTitle => 'Кездесу бір сағатқа жетпей басталады';

  @override
  String get eventEditorSoonMessage =>
      'Қатысушыларға 24 сағат бұрынғы еске салу келмейді. Бәрібір жариялауға болады.';

  @override
  String eventEditorPlaceClosedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'дүйсенбіде',
        'tue': 'сейсенбіде',
        'wed': 'сәрсенбіде',
        'thu': 'бейсенбіде',
        'fri': 'жұмада',
        'sat': 'сенбіде',
        'other': 'жексенбіде',
      },
    );
    return '$place $_temp0 $hours жұмыс істейді, кездесу $time-де. Орынмен келіссеңіз, жариялауға болады.';
  }

  @override
  String eventEditorPlaceClosedDayMessage(String place, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'дүйсенбіде',
        'tue': 'сейсенбіде',
        'wed': 'сәрсенбіде',
        'thu': 'бейсенбіде',
        'fri': 'жұмада',
        'sat': 'сенбіде',
        'other': 'жексенбіде',
      },
    );
    return '$place $_temp0 жұмыс істемейді. Орынмен келіссеңіз, жариялауға болады.';
  }

  @override
  String get eventEditorHoursChangedTitle => 'Орынның жұмыс уақыты өзгерді';

  @override
  String eventEditorHoursChangedMessage(
    String place,
    String weekday,
    String hours,
    String time,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'дүйсенбіде',
        'tue': 'сейсенбіде',
        'wed': 'сәрсенбіде',
        'thu': 'бейсенбіде',
        'fri': 'жұмада',
        'sat': 'сенбіде',
        'other': 'жексенбіде',
      },
    );
    return '$place енді $_temp0 $hours жұмыс істейді, кездесуіңіз $time-де. Мекенжай сақталды — уақытты немесе орынды өзгертіңіз.';
  }

  @override
  String eventEditorHoursChangedDayMessage(String place, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      weekday,
      {
        'mon': 'дүйсенбіде',
        'tue': 'сейсенбіде',
        'wed': 'сәрсенбіде',
        'thu': 'бейсенбіде',
        'fri': 'жұмада',
        'sat': 'сенбіде',
        'other': 'жексенбіде',
      },
    );
    return '$place енді $_temp0 жұмыс істемейді. Мекенжай сақталды — уақытты немесе орынды өзгертіңіз.';
  }

  @override
  String get eventEditorDatePickerTitle => 'Күнді таңдаңыз';

  @override
  String get eventEditorDatePickerConfirm => 'Күнді таңдау';

  @override
  String get eventEditorJoinOpenUnavailable =>
      'Екі адамдық кездесулерге қолжетімсіз';

  @override
  String get eventEditorJoinAdjustedTitle => 'Тек өтінім бойынша жазылу';

  @override
  String get eventEditorLanguagesHelper =>
      'Қолданба тілі қойылды — өзгертуге болады';

  @override
  String get eventEditorErrorLanguages => 'Кемінде бір тілді таңдаңыз';

  @override
  String get eventEditorWhereHint =>
      'Алматының танымал орындары немесе кез келген мекенжай';

  @override
  String get eventEditorWherePopular => 'Танымал орындардан таңдау';

  @override
  String get eventEditorWhereAddress => 'Мекенжайды енгізу';

  @override
  String get eventEditorWhereChange => 'Орынды өзгерту';

  @override
  String get eventEditorMeetingPointPlaceholder =>
      'Мысалы, Медеу жанындағы тұрақ';

  @override
  String get eventEditorMeetingPointHelper =>
      'Міндетті емес. Басталар алдында қайда жиналамыз';

  @override
  String get eventEditorPhotosAltPlaceholder =>
      'Мысалы: соқпақтағы бұлақ жанындағы топ';

  @override
  String eventEditorPhotoName(int index) {
    return 'Фото $index';
  }

  @override
  String eventEditorPhotoSize(String size) {
    return '$size МБ';
  }

  @override
  String get eventEditorPhotoUploadingStatus => 'Жүктелуде…';

  @override
  String get eventEditorPhotoFailedStatus =>
      'Жүктеу мүмкін болмады — қайталаңыз';

  @override
  String get eventEditorPhotoFailedMessage => 'Тіркемені жүктеу мүмкін болмады';

  @override
  String get eventEditorPhotoMenuTitle => 'Кездесу фотолары';

  @override
  String get eventEditorPhotoTake => 'Фотоға түсіру';

  @override
  String get eventEditorPhotoGallery => 'Галереядан таңдау';

  @override
  String get eventEditorPhotoDelete => 'Фотоны жою';

  @override
  String get eventEditorCameraAccessTitle =>
      'Kezin-ге камераны пайдалануға рұқсат бересіз бе?';

  @override
  String get eventEditorCameraAccessMessage =>
      'Камера кездесу орнын суретке түсіру үшін қажет.';

  @override
  String get eventEditorPhotosAccessTitle =>
      'Kezin-ге фотоларға қол жеткізуге рұқсат бересіз бе?';

  @override
  String get eventEditorPhotosAccessMessage =>
      'Фотолар оларды кездесуге қосу үшін қажет. Kezin тек таңдалған фотоларды көреді.';

  @override
  String get eventEditorAllow => 'Рұқсат беру';

  @override
  String get eventEditorNotNow => 'Қазір емес';

  @override
  String get eventEditorCameraDenied => 'Камераға рұқсат жоқ';

  @override
  String get eventEditorPhotosDenied => 'Фотоларға рұқсат жоқ';

  @override
  String get eventEditorAccessDeniedMessage =>
      'Құрылғы баптауларында рұқсат беріңіз. Жоба сақталды.';

  @override
  String get eventEditorOpenSettings => 'Баптауларды ашу';

  @override
  String get eventEditorRestrictionWho => 'Кім жазыла алады';

  @override
  String get eventEditorRestrictionWomen => 'Тек әйелдерге';

  @override
  String get eventEditorRestrictionMen => 'Тек ерлерге';

  @override
  String get eventEditorRestrictionAge => 'Жасы бойынша';

  @override
  String eventEditorRestrictionAgeRange(int min, int max) {
    return '$min жастан $max жасқа дейін';
  }

  @override
  String eventEditorRestrictionAgeFrom(int min) {
    return '$min жастан бастап';
  }

  @override
  String get eventEditorEquipmentHelper => 'Өзіңізбен не алу керек';

  @override
  String get eventEditorCostCheckbox => 'Kezin-нен тыс шығындар';

  @override
  String get eventEditorCostDescription =>
      'Мысалы, билеттер немесе жалға алу. Kezin ештеңе алмайды';

  @override
  String get eventEditorCostAmountLabel => 'Сома, ₸';

  @override
  String get eventEditorCostAmountHelper => 'Бір адамнан';

  @override
  String get eventEditorErrorCostAmount => 'Соманы көрсетіңіз';

  @override
  String get eventEditorCostCoversLabel => 'Нені қамтиды';

  @override
  String get eventEditorCostCoversPlaceholder =>
      'Мысалы: саябаққа кіру және трансфер';

  @override
  String get eventEditorErrorCostCovers => 'Сомаға не кіретінін көрсетіңіз';

  @override
  String get eventEditorCostHowPaidLabel => 'Қалай төленеді';

  @override
  String get eventEditorCostHowPaidOnSite => 'Орнында ұйымдастырушыға';

  @override
  String get eventEditorCostHowPaidTransfer => 'Ұйымдастырушыға аударыммен';

  @override
  String get eventEditorCostHowPaidVenue => 'Орнында, әркім өзі үшін';

  @override
  String get eventEditorCostNotice =>
      'Шығындар кездесу карточкасында көрсетіледі. Төлем Kezin-нен тыс жүреді.';

  @override
  String get eventEditorRuleText =>
      'Қауымдастық ережелерінің P19 ережесі: жыныстық мақсаттағы және танысуға арналған кездесулерге тыйым салынған. Кездесудің атауы мен сипаттамасы оларға шақырмауы керек.';

  @override
  String get eventEditorRuleClose => 'Түсінікті';

  @override
  String get eventEditorCategoriesTitle => 'Санат';

  @override
  String get pendingActionCreateEvent => 'кездесу құру';

  @override
  String get eventActionEditDescription =>
      'Атауы, уақыты, орны және сипаттамасы';

  @override
  String get eventActionDuplicateDescription =>
      'Дәл сол деректері бар жаңа кездесу';

  @override
  String get eventActionInviteLinkDescription =>
      'Жасау, көшіру немесе қайтарып алу';

  @override
  String get eventCancelActionDescription => 'Қатысушыларға хабарлама келеді';

  @override
  String get eventRequestsTab => 'Өтініштер';

  @override
  String get eventRosterTab => 'Қатысушылар';

  @override
  String get eventWaitlistTab => 'Күту';
}
