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
  String get eventPageMeetMarker => 'Жиналатын орын';

  @override
  String get eventPageVisitMarker => 'Кездесу орны';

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
  String get eventEditorClose => 'Жабу';

  @override
  String get eventEditorLoadingTitle => 'Форманы ашудамыз';

  @override
  String get eventEditorChoiceTitle => 'Аяқталмаған кездесуіңіз бар';

  @override
  String get eventEditorChoiceDescription =>
      'Тоқтаған жерден жалғастырыңыз немесе жаңасын бастаңыз.';

  @override
  String get eventEditorContinueDraft => 'Жобаны жалғастыру';

  @override
  String get eventEditorNewEvent => 'Жаңа кездесу';

  @override
  String get eventEditorVisibilityLabel => 'Кездесуді кім көреді';

  @override
  String get eventEditorVisibilityPublic => 'Ашық';

  @override
  String get eventEditorVisibilityPrivate => 'Жеке';

  @override
  String get eventEditorTitleLabel => 'Атауы';

  @override
  String get eventEditorDescriptionLabel => 'Сипаттамасы';

  @override
  String get eventEditorCategoryLabel => 'Санат';

  @override
  String get eventEditorCategoryPlaceholder => 'Санатты таңдаңыз';

  @override
  String get eventEditorCategoriesEmpty => 'Санаттар әзірге жоқ';

  @override
  String get eventEditorCategoriesFailed =>
      'Санаттар жүктелмеді. Енгізгеніңіз сақталды.';

  @override
  String get eventEditorStartDate => 'Басталу күні';

  @override
  String get eventEditorStartTime => 'Басталу уақыты';

  @override
  String get eventEditorEndDate => 'Аяқталу күні';

  @override
  String get eventEditorEndTime => 'Аяқталу уақыты';

  @override
  String get eventEditorTimezone => 'Алматы уақыты';

  @override
  String get eventEditorPickerConfirm => 'Растау';

  @override
  String get eventEditorPickerDone => 'Дайын';

  @override
  String get eventEditorCapacityLabel => 'Адам саны';

  @override
  String get eventEditorCapacityHelper => 'Сізді қоса, кемінде 2';

  @override
  String get eventEditorJoinPolicyLabel => 'Қалай қосылады';

  @override
  String get eventEditorJoinOpen => 'Еркін';

  @override
  String get eventEditorJoinApproval => 'Мақұлдау арқылы';

  @override
  String get eventEditorJoinOpenDescription => 'Орын болғанша бірден жазылады';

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
      '2 адамға арналған ашық кездесу әр өтінімді мақұлдауды қажет етеді, сондықтан «Мақұлдау арқылы» таңдалды.';

  @override
  String get eventEditorLanguagesLabel => 'Кездесу тілдері';

  @override
  String get eventEditorLanguagesAdd => 'Тіл қосу';

  @override
  String get eventEditorLanguagesPlaceholder => 'Тілдерді таңдаңыз';

  @override
  String get eventEditorLanguageRu => 'Орыс тілі';

  @override
  String get eventEditorLanguageKk => 'Қазақ тілі';

  @override
  String get eventEditorLanguageEn => 'Ағылшын тілі';

  @override
  String get eventEditorLanguageOther => 'Басқа';

  @override
  String get eventEditorRestrictionCheckbox => 'Шектеу қосу';

  @override
  String get eventEditorRestrictionDescription =>
      'Жасы немесе жынысы бойынша, әрдайым себебімен.';

  @override
  String get eventEditorAgeMinLabel => 'Ең төменгі жас';

  @override
  String get eventEditorAgeMaxLabel => 'Ең жоғарғы жас (міндетті емес)';

  @override
  String get eventEditorGenderLabel => 'Жынысы';

  @override
  String get eventEditorGenderPlaceholder => 'Кез келген';

  @override
  String get eventEditorGenderFemale => 'Әйелдер';

  @override
  String get eventEditorGenderMale => 'Ерлер';

  @override
  String get eventEditorJustificationLabel => 'Шектеу себебі';

  @override
  String get eventEditorJustificationPlaceholder => 'Себебін таңдаңыз';

  @override
  String get eventEditorJustificationComfort => 'Топтағы жайлылық пен сенім';

  @override
  String get eventEditorJustificationAge => 'Жасқа сай іс-әрекет';

  @override
  String get eventEditorJustificationVenue => 'Орын немесе заң талабы';

  @override
  String get eventEditorSkillLabel => 'Дайындық деңгейі';

  @override
  String get eventEditorSkillPlaceholder => 'Көрсетілмеген';

  @override
  String get eventEditorSkillAny => 'Кез келген деңгей';

  @override
  String get eventEditorSkillBeginner => 'Бастаушы';

  @override
  String get eventEditorSkillIntermediate => 'Орташа';

  @override
  String get eventEditorSkillAdvanced => 'Жоғары';

  @override
  String get eventEditorEquipmentLabel => 'Не алу керек';

  @override
  String get eventEditorEquipmentPlaceholder => 'Мысалы, кроссовка мен су';

  @override
  String get eventEditorErrorRequired => 'Бұл өрісті толтырыңыз';

  @override
  String get eventEditorErrorVisibility => 'Ашық немесе жеке екенін таңдаңыз';

  @override
  String eventEditorErrorLength(int min, int max) {
    return '$min мен $max таңба аралығында';
  }

  @override
  String get eventEditorErrorStartInPast => 'Басталуы болашақта болуы керек';

  @override
  String get eventEditorErrorEndBeforeStart =>
      'Аяқталуы басталудан кейін болуы керек';

  @override
  String get eventEditorErrorCapacity => 'Кемінде 2 адам: сіз және тағы біреу';

  @override
  String get eventEditorErrorAgeBelowAdult => 'Ең төменгісі — 18 жас';

  @override
  String get eventEditorErrorAgeRange =>
      'Ең жоғарғы жас ең төменгіден кем болмауы керек';

  @override
  String get eventEditorErrorJustification => 'Шектеу себебін таңдаңыз';

  @override
  String get eventEditorErrorRestrictionEmpty =>
      'Жасын немесе жынысын көрсетіңіз не шектеуді алып тастаңыз';

  @override
  String get eventPlaceTitle => 'Кездесу орны';

  @override
  String get eventPlaceTabPlaces => 'Танымал орындар';

  @override
  String get eventPlaceTabAddress => 'Мекенжайды енгізу';

  @override
  String get eventPlaceSearchLabel => 'Атауы бойынша іздеу';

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
  String get eventPlaceAbout => 'Орын туралы';

  @override
  String get eventPlaceHowToGet => 'Қалай жетуге болады';

  @override
  String get eventPlaceTips => 'Кеңестер';

  @override
  String get eventPlaceWeeklyHours => 'Жұмыс уақыты';

  @override
  String get eventPlaceDayClosed => 'Жабық';

  @override
  String get eventPlaceClosedAtTime => 'Орын осы уақытта жабық';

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
  String get eventEditorLocationLabel => 'Іс-шара орны';

  @override
  String get eventEditorLocationChoose =>
      'Орынды таңдаңыз немесе мекенжайды енгізіңіз';

  @override
  String get eventEditorLocationChange => 'Өзгерту';

  @override
  String get eventEditorLocationNoPoint => 'Картадағы нүкте әзірге қойылмаған';

  @override
  String get eventEditorMeetingPointLabel => 'Кездесу нүктесі (міндетті емес)';

  @override
  String get eventEditorMeetingPointAdd => 'Кездесу нүктесін қосу';

  @override
  String get eventEditorMeetingPointRemove => 'Алып тастау';

  @override
  String get eventEditorMeetingNoteLabel => 'Кездесу нүктесіне түсініктеме';

  @override
  String get eventEditorPhotosLabel => 'Фото';

  @override
  String get eventEditorPhotosHint =>
      '5 фотоға дейін, JPEG, PNG немесе HEIC, әрқайсысы 10 МБ-қа дейін. Біріншісі — мұқаба.';

  @override
  String get eventEditorPhotosAdd => 'Фото қосу';

  @override
  String get eventEditorPhotosAltLabel => 'Фотолар сипаттамасы';

  @override
  String get eventEditorPhotosAltHelper =>
      'Міндетті емес. Барлық фотоға бір сипаттама: оларда не бар екенін көре алмайтындарға.';

  @override
  String get eventEditorPhotoCover => 'Мұқаба';

  @override
  String get eventEditorPhotoMoveLeft => 'Солға';

  @override
  String get eventEditorPhotoMoveRight => 'Оңға';

  @override
  String eventEditorPhotoPosition(int index, int total) {
    return 'Фото $index/$total';
  }

  @override
  String get eventEditorPhotoRemove => 'Фотоны алып тастау';

  @override
  String eventEditorPhotoUploading(String filename) {
    return '$filename жүктелуде';
  }

  @override
  String eventEditorPhotoTooLarge(String filename) {
    return '$filename 10 МБ-тан үлкен';
  }

  @override
  String eventEditorPhotoUnsupported(String filename) {
    return '$filename — JPEG, PNG немесе HEIC фотосы емес';
  }

  @override
  String eventEditorPhotoUnreadable(String filename) {
    return '$filename жарамады және алынып тасталды';
  }

  @override
  String eventEditorPhotoFailed(String filename) {
    return '$filename жүктелмеді. Қайта қосып көріңіз.';
  }

  @override
  String get eventEditorPhotoDismiss => 'Түсінікті';

  @override
  String get eventEditorPublish => 'Жариялау';

  @override
  String get eventEditorPublishFixFields =>
      'Белгіленген өрістерді түзетіңіз. Жоба сақталды.';

  @override
  String get eventEditorPublished => 'Кездесу жарияланды';

  @override
  String get eventEditorUnderReview =>
      'Қарауға жіберілді. Шешім шыққанда хабарлаймыз.';

  @override
  String get eventEditorRestrictedTitle => 'Қазір кездесу жариялауға болмайды';

  @override
  String get eventEditorRestrictedDescription =>
      'Аккаунтыңызда кездесу ұйымдастыру шектелген. Жоба сақталды.';

  @override
  String get eventEditorRestrictedAppeal => 'Шағымдану';

  @override
  String get eventEditorRestrictedClose => 'Жабу';

  @override
  String get eventEditorProhibitedTitle => 'Жариялаудан бас тартылды';

  @override
  String get eventEditorProhibitedDescription =>
      'Атауы немесе сипаттамасы Қауымдастық ережелерінің P19 ережесін бұзады: жыныстық мақсаттағы немесе танысуға арналған кездесулерге тыйым салынған. Мәтінді өзгертіп, қайта көріңіз.';

  @override
  String get eventEditorProhibitedEdit => 'Мәтінді өзгерту';

  @override
  String get eventEditorPhotoInvalid =>
      'Фото жарамады. Оны алып тастап, қайта қосыңыз.';

  @override
  String get eventEditorErrorPointMissing =>
      'Картадағы нүктені қою үшін мекенжайды іздеуден таңдаңыз';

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
      'Сақталды. Модератор жаңа мәтінді қарағанша кездесу жасырылған.';

  @override
  String get eventEditNoticeTitle => 'Қатысушыларға хабарлаймыз';

  @override
  String get eventEditNoticeDescription =>
      'Сіз күнді, уақытты немесе орынды өзгерттіңіз. Қосылғандар мен күтушілерге хабарланады, растаулары қайта сұралады, 24 сағат ішінде айыпсыз шыға алады.';

  @override
  String get eventEditNoticeConfirm => 'Өзгерістерді сақтау';

  @override
  String get eventEditNoticeKeep => 'Түзетуді жалғастыру';

  @override
  String get eventEditErrorCapacity =>
      'Орын саны қосылғандар санынан кем болмауы керек.';

  @override
  String get eventEditErrorRestriction =>
      'Қатысушылар қосылғаннан кейін шектеу қосуға болмайды. Кездесуді бас тартып, қайта жасаңыз.';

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
  String get eventRequestsTitle => 'Қатысу өтініштері';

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
  String get eventRosterTitle => 'Кім барады';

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
  String get eventWaitlistTitle => 'Күту тізімі';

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
}
