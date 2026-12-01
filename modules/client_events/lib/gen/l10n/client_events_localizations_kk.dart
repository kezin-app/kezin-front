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
  String get eventPageDetailsTitle => 'Мәліметтер';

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
}
