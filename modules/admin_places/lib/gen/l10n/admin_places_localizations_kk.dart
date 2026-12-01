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
  String get placesColumnSubtype => 'Түршесі';

  @override
  String get placesColumnDistrict => 'Аудан';

  @override
  String get placesColumnState => 'Күйі';

  @override
  String get placesColumnConfirmed => 'Деректер';

  @override
  String get placesColumnUpdated => 'Соңғы өзгеріс';

  @override
  String get placesColumnActions => 'Әрекеттер';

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
}
