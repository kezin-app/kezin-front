// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_places_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminPlacesLocalizationsKk extends AdminPlacesLocalizations {
  AdminPlacesLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get placesTitle => 'Орындар';

  @override
  String get placesDescription =>
      'Ұйымдастырушылар кездесулеріне таңдайтын танымал орындар каталогы.';

  @override
  String get placesTableLabel => 'Орындар кестесі';

  @override
  String get placesArchiveNotice =>
      'Мұрағатталған орын таңдаудан жоғалады. Оны қолданып жүрген кездесулердің мекенжайы сақталады.';

  @override
  String get placesRefresh => 'Жаңарту';

  @override
  String get placesRetry => 'Қайталау';

  @override
  String get placesFilterAll => 'Барлығы';

  @override
  String get placesFilterActive => 'Белсенді';

  @override
  String get placesFilterArchived => 'Мұрағатта';

  @override
  String get placesFilterNotConfirmed => 'Тек 90 күн расталмағандар';

  @override
  String get placesColumnName => 'Атауы';

  @override
  String get placesColumnKind => 'Түрі';

  @override
  String get placesColumnState => 'Күйі';

  @override
  String get placesColumnConfirmed => 'Деректер расталды';

  @override
  String get placesColumnUpdated => 'Соңғы өзгеріс';

  @override
  String get placesColumnActions => 'Әрекеттер';

  @override
  String placesActionsSemantics(String name) {
    return 'Әрекеттер: $name';
  }

  @override
  String get placeKindNature => 'Табиғат';

  @override
  String get placeKindVenue => 'Орын';

  @override
  String get placeSubtypeMountain => 'Тау';

  @override
  String get placeSubtypeTrail => 'Соқпақ';

  @override
  String get placeSubtypePark => 'Саябақ';

  @override
  String get placeSubtypeLake => 'Көл';

  @override
  String get placeSubtypeCafe => 'Кафе';

  @override
  String get placeSubtypeAnticafe => 'Антикафе';

  @override
  String get placeSubtypeSportsHall => 'Спорт залы';

  @override
  String get placeSubtypeStudio => 'Студия';

  @override
  String get placeSubtypeOther => 'Басқа';

  @override
  String get placeStateActive => 'Белсенді';

  @override
  String get placeStateArchived => 'Мұрағатта';

  @override
  String placeConfirmedOn(String date) {
    return 'Деректер $date расталды';
  }

  @override
  String get placeNeverConfirmed => 'Деректер әлі расталған жоқ';

  @override
  String get placeNotConfirmed90Days => '90 күн расталмаған';

  @override
  String get placesEmptyTitle => 'Орындар жоқ';

  @override
  String get placesEmptyDescription => 'Бұл сүзгілерге сәйкес орын жоқ.';

  @override
  String get placesErrorTitle => 'Орындар жүктелмеді';

  @override
  String get placesErrorDescription => 'Біраздан кейін қайталап көріңіз.';

  @override
  String get placesOfflineTitle => 'Байланыс жоқ';

  @override
  String get placesOfflineDescription =>
      'Интернетке қосылып, қайталап көріңіз.';

  @override
  String placesPagination(int page, int pages) {
    return '$page-бет, барлығы $pages';
  }

  @override
  String get placesArchive => 'Мұрағатқа';

  @override
  String get placesRestore => 'Қайтару';

  @override
  String placesArchiveSemantics(String name) {
    return 'Мұрағатқа жіберу: $name';
  }

  @override
  String placesRestoreSemantics(String name) {
    return 'Мұрағаттан қайтару: $name';
  }

  @override
  String get placesArchiveTitle => 'Орынды мұрағатқа жіберу керек пе?';

  @override
  String get placesArchiveDescription =>
      'Орын таңдаудан жоғалады. Оны қолданып жүрген кездесулердің мекенжайы мен орын картасы сақталады.';

  @override
  String get placesRestoreTitle => 'Орынды мұрағаттан қайтару керек пе?';

  @override
  String get placesRestoreDescription => 'Орын таңдауда қайта пайда болады.';

  @override
  String get placesReasonLabel => 'Себебі';

  @override
  String get placesReasonHelper =>
      '5 пен 1000 таңба аралығы. Сервер оны сіздің атыңыз бен уақытыңызбен журналға жазады.';

  @override
  String get placesReasonError => '5 пен 1000 таңба аралығында енгізіңіз.';

  @override
  String get placesCancel => 'Бас тарту';

  @override
  String get placesArchived => 'Орын мұрағатқа жіберілді';

  @override
  String get placesRestored => 'Орын мұрағаттан қайтарылды';

  @override
  String get placesActionErrorTitle => 'Өзгеріс сақталмады';

  @override
  String get placesError => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get placesErrorForbidden =>
      'Рөліңіз орындарды өзгертуге рұқсат бермейді.';

  @override
  String get placesErrorNotFound => 'Бұл орын енді жоқ.';

  @override
  String get placesErrorArchived => 'Бұл орын мұрағатта тұр.';

  @override
  String get placesErrorNotArchived => 'Бұл орын мұрағатта емес.';

  @override
  String get placesErrorReason => 'Себепті түзетіңіз: 5 пен 1000 таңба қажет.';

  @override
  String get placesErrorSort => 'Мұндай сұрыптау қолжетімсіз.';

  @override
  String get placesAdd => 'Орын қосу';

  @override
  String get placesEdit => 'Өзгерту';

  @override
  String get placesView => 'Ашу';

  @override
  String placesEditSemantics(String name) {
    return 'Өзгерту: $name';
  }

  @override
  String placesViewSemantics(String name) {
    return 'Ашу: $name';
  }

  @override
  String get placeFormBack => 'Орындарға оралу';

  @override
  String get placeFormAddTitle => 'Жаңа орын';

  @override
  String get placeFormEditTitle => 'Орынды өзгерту';

  @override
  String get placeFormLoading => 'Орын жүктелуде';

  @override
  String get placeFormLoadErrorTitle => 'Орын жүктелмеді';

  @override
  String get placeFormMissingDescription =>
      'Тізімге оралып, басқа орынды таңдаңыз.';

  @override
  String get placeFormReadOnlyRole =>
      'Рөліңіз каталогты оқуға рұқсат береді, бірақ өзгертуге болмайды.';

  @override
  String get placeFormArchivedNotice =>
      'Орын мұрағатта. Өзгерту үшін оны тізімнен қайтарыңыз.';

  @override
  String get placeFormConfirmationNotice =>
      'Сағаттарды, ерекшеліктерді немесе кіру ережелерін өзгертсеңіз, растау күні бүгінгі болады.';

  @override
  String get placeFormOrganizersNotice =>
      'Сервер жаңа сағаттан тыс жақын кездесулердің ұйымдастырушыларына хабарлайды және әр өзгерісті атыңыз бен уақытыңызбен жазады.';

  @override
  String get placeFormSectionBasics => 'Түрі мен орналасуы';

  @override
  String get placeFormSectionTexts => 'Мәтіндер';

  @override
  String get placeFormSectionLocation => 'Мекенжай және картадағы нүкте';

  @override
  String get placeFormSectionHours => 'Жұмыс уақыты';

  @override
  String get placeFormSectionAccess => 'Кіру ережелері';

  @override
  String get placeFormSubtype => 'Түршесі';

  @override
  String get placeFormCity => 'Қала';

  @override
  String get placeFormDistrict => 'Аудан';

  @override
  String get placeFormDistrictHelper =>
      'Бос қалдырыңыз: аудан картадағы нүктеден анықталады.';

  @override
  String get placeFormLanguageRu => 'RU';

  @override
  String get placeFormLanguageKk => 'KK';

  @override
  String get placeFormLanguageEn => 'EN';

  @override
  String get placeFormName => 'Атауы';

  @override
  String get placeFormShortDescription => 'Қысқаша сипаттама';

  @override
  String get placeFormDescription => 'Сипаттама';

  @override
  String get placeFormHowToGet => 'Қалай жетуге болады';

  @override
  String get placeFormTips => 'Кеңестер';

  @override
  String get placeFormTextHelper =>
      'Алдымен орысша мәтінді жазыңыз; қазақша және ағылшынша міндетті емес, автоматты түрде аударылмайды.';

  @override
  String get placeFormAddress => 'Мекенжай';

  @override
  String get placeFormChooseOnMap => 'Картадан таңдау';

  @override
  String placeFormPoint(String lat, String lng) {
    return 'Картадағы нүкте: $lat, $lng';
  }

  @override
  String get placeFormPointMissing => 'Картадағы нүкте әлі таңдалмаған.';

  @override
  String get placeFormPickerTitle => 'Орынды таңдау';

  @override
  String get placeFormPickerSearch => 'Атауы немесе мекенжайы';

  @override
  String get placeFormPickerSearchHint => 'Кемінде екі әріп енгізіңіз';

  @override
  String get placeFormPickerEmpty => 'Ештеңе табылмады.';

  @override
  String placeFormPickerCoordinates(String lat, String lng) {
    return '$lat, $lng';
  }

  @override
  String get placeFormPickerSelected => 'Таңдалған орын';

  @override
  String get placeFormPickerChoose => 'Осы орынды таңдау';

  @override
  String get placeFormPickerErrorTitle => 'Іздеу сәтсіз болды';

  @override
  String get placeFormPickerErrorMessage => 'Біраздан кейін қайталап көріңіз.';

  @override
  String get placeFormPickerConfirm => 'Дайын';

  @override
  String get placeFormPickerEmptyValue => 'Таңдау';

  @override
  String get placeFormHoursTitle => 'Апта бойынша сағаттар';

  @override
  String get placeFormHoursHelper =>
      'Орын ашық болатын аралықтарды қосыңыз. Аралықсыз күн демалыс күні болып саналады. Жабылу уақыты ашылудан ерте болса, түн ортасынан кейін деген сөз.';

  @override
  String get placeFormDayClosed => 'Жабық';

  @override
  String get placeFormAddInterval => 'Аралық қосу';

  @override
  String placeFormAddIntervalSemantics(String day) {
    return 'Аралық қосу: $day';
  }

  @override
  String get placeFormOpens => 'Ашылады';

  @override
  String get placeFormCloses => 'Жабылады';

  @override
  String placeFormRemoveInterval(String day) {
    return 'Аралықты жою: $day';
  }

  @override
  String get placeWeekdayMonday => 'Дүйсенбі';

  @override
  String get placeWeekdayTuesday => 'Сейсенбі';

  @override
  String get placeWeekdayWednesday => 'Сәрсенбі';

  @override
  String get placeWeekdayThursday => 'Бейсенбі';

  @override
  String get placeWeekdayFriday => 'Жұма';

  @override
  String get placeWeekdaySaturday => 'Сенбі';

  @override
  String get placeWeekdaySunday => 'Жексенбі';

  @override
  String get placeFormExceptionsTitle => 'Ерекшеліктер';

  @override
  String get placeFormExceptionsHelper =>
      'Сағаттар әдеттегі аптадан өзгеше күндер: мереке, демалыс, басқа сағаттар.';

  @override
  String get placeFormAddException => 'Ерекшелік қосу';

  @override
  String get placeFormExceptionDate => 'Ерекшелік күні';

  @override
  String get placeFormExceptionClosed => 'Сол күні жабық';

  @override
  String get placeFormExceptionNote => 'Ескертпе';

  @override
  String get placeFormRemoveException => 'Ерекшелікті жою';

  @override
  String get placeFormSeasonText => 'Маусым';

  @override
  String get placeFormSeasonStart => 'Маусым басталуы';

  @override
  String get placeFormSeasonEnd => 'Маусым аяқталуы';

  @override
  String get placeFormEntryText => 'Кіру тәртібі';

  @override
  String get placeFormPassRequired => 'Рұқсатнама қажет';

  @override
  String get placeFormCategories => 'Кездесу санаттары';

  @override
  String get placeFormCategoriesAdd => 'Санат қосу';

  @override
  String get placeFormSave => 'Сақтау';

  @override
  String get placeFormConfirm => 'Деректер әлі де дұрыс';

  @override
  String get placeFormSaved => 'Орын сақталды';

  @override
  String get placeFormConfirmed => 'Растау күні енді бүгін';

  @override
  String get placeFormSaveErrorTitle => 'Орын сақталмады';

  @override
  String get placeFormConfirmErrorTitle => 'Күн расталмады';

  @override
  String get placeFormIssuesSummary =>
      'Кейбір өрістерді түзету керек. Олар белгіленген.';

  @override
  String get placeFormIssueRequired => 'Бұл өріс міндетті.';

  @override
  String get placeFormIssueTooLong => 'Мәтін тым ұзын.';

  @override
  String get placeFormIssueRussianMissing => 'Алдымен орысша мәтінді жазыңыз.';

  @override
  String get placeFormIssueInvalid => 'Бұл мән қабылданбайды.';

  @override
  String get placeFormErrorChanged =>
      'Сіз ашқаннан кейін бұл орынды басқа қызметкер өзгертті, сондықтан ештеңе сақталмады. Енгізген деректеріңіз формада қалды. Өзгерістеріңізді жазып алып, орынды қайта ашыңыз да, оларды ағымдағы нұсқаға енгізіңіз.';

  @override
  String get placeFormErrorArchived =>
      'Орын мұрағатта. Өзгерту үшін оны қайтарыңыз.';

  @override
  String get placeFormErrorKindFields =>
      'Орынға жұмыс уақыты, табиғат орнына кіру ережелері қажет.';

  @override
  String get placeFormErrorHours =>
      'Жұмыс уақыты немесе ерекшеліктер дұрыс емес.';

  @override
  String get placeFormErrorPhoto => 'Орынның суреті қабылданбады.';

  @override
  String get placeFormErrorPhotoAlt =>
      'Әр суретке орысша, қазақша және ағылшынша балама мәтін қажет.';

  @override
  String get placeFormErrorCatalog => 'Қала, аудан немесе санат каталогта жоқ.';

  @override
  String get placeFormErrorValidation =>
      'Кейбір мәндер қабылданбайды. Форманы қарап шығып, қайталап көріңіз.';

  @override
  String get placeFormSectionPhotos => 'Суреттер';

  @override
  String get placeFormPhotosHelper =>
      '10 суретке дейін, JPEG, PNG немесе HEIC, әрқайсысы 10 МБ-қа дейін. Бірінші сурет — мұқаба. Әр суретке орысша, қазақша және ағылшынша балама мәтін қажет.';

  @override
  String get placeFormPhotosFull =>
      'Орында 10 сурет бар. Басқасын қосу үшін біреуін жойыңыз.';

  @override
  String get placeFormPhotoUploadLabel => 'Сурет қосу';

  @override
  String get placeFormPhotoUploadHint =>
      'Файлды осында сүйреңіз немесе таңдаңыз';

  @override
  String get placeFormPhotoChoose => 'Файл таңдау';

  @override
  String get placeFormPhotoRequirements =>
      'JPEG, PNG немесе HEIC, 10 МБ-қа дейін';

  @override
  String get placeFormPhotoUploading => 'Сурет жүктелуде';

  @override
  String get placeFormPhotoRetry => 'Қайталау';

  @override
  String get placeFormPhotoDismiss => 'Жабу';

  @override
  String get placeFormPhotoCover => 'Мұқаба';

  @override
  String placeFormPhotoPosition(int position, int count) {
    return '$position-сурет, барлығы $count';
  }

  @override
  String get placeFormPhotoAlt => 'Балама мәтін';

  @override
  String get placeFormPhotoAltHelper =>
      'Суретті экран оқу бағдарламасын қолданатындарға сипаттаңыз.';

  @override
  String get placeFormPhotoAltMissing =>
      'Балама мәтінді орысша, қазақша және ағылшынша жазыңыз.';

  @override
  String placeFormPhotoMoveUp(int position) {
    return '$position-суретті жоғары жылжыту';
  }

  @override
  String placeFormPhotoMoveDown(int position) {
    return '$position-суретті төмен жылжыту';
  }

  @override
  String placeFormPhotoRemove(int position) {
    return '$position-суретті жою';
  }

  @override
  String placeFormPhotoDrag(int position) {
    return 'Ретті өзгерту үшін $position-суретті сүйреңіз';
  }

  @override
  String get placeFormPhotoErrorTooLarge => 'Файл 10 МБ-тан үлкен.';

  @override
  String get placeFormPhotoErrorFormat =>
      'JPEG, PNG немесе HEIC файлын таңдаңыз.';

  @override
  String get placeFormPhotoErrorUnreadable =>
      'Файлды сурет ретінде оқу мүмкін болмады.';

  @override
  String get placeFormPhotoErrorMissing =>
      'Файл серверге жетпеді. Қайталап көріңіз.';

  @override
  String get placeFormPhotoErrorUnavailable =>
      'Сурет қоймасы қолжетімсіз. Біраздан кейін қайталаңыз.';
}
