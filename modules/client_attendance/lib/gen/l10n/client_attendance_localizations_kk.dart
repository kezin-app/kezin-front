// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientAttendanceLocalizationsKk extends ClientAttendanceLocalizations {
  ClientAttendanceLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get eventQrTitle => 'Кездесудің QR-коды';

  @override
  String get eventQrHint =>
      'Бұл кодты кездесу орнында қатысушыларға көрсетіңіз.';

  @override
  String eventQrMarked(int marked, int total) {
    return 'Белгіленді: $marked / $total';
  }

  @override
  String eventQrWindow(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String toString = toDateFormat.format(to);

    return 'Код $fromString бастап $toString дейін жарамды.';
  }

  @override
  String get eventQrMarkManually => 'Қолмен белгілеу';

  @override
  String get eventQrNotYetValid => 'Код әлі жарамды емес.';

  @override
  String get eventQrExpired => 'Кодтың мерзімі аяқталды.';

  @override
  String get eventQrLoadingTitle => 'Код жүктелуде';

  @override
  String get eventQrLoadingDescription => 'Бір сәт күтіңіз.';

  @override
  String get eventQrUnavailableTitle => 'Код қолжетімсіз';

  @override
  String get eventQrUnavailableDescription =>
      'QR-код тек жарияланған және бас тартылмаған кездесудің авторына көрсетіледі.';

  @override
  String get eventQrOfflineTitle => 'Байланыс жоқ';

  @override
  String get eventQrOfflineDescription =>
      'Кодты көрсету үшін интернетке қосылыңыз.';

  @override
  String get eventQrErrorTitle => 'Кодты жүктеу мүмкін болмады';

  @override
  String get eventQrRetry => 'Қайталау';

  @override
  String get eventQrBack => 'Артқа';

  @override
  String get scannerTitle => 'QR-кодты сканерлеу';

  @override
  String get scannerHint => 'Камераны кездесу авторының QR-кодына бағыттаңыз';

  @override
  String get scannerChecking => 'Қатысуыңыз белгіленуде…';

  @override
  String get scannerDoneTitle => 'Сіз белгілендіңіз';

  @override
  String get scannerDoneDescription => 'Кездесуге қатысуыңыз жазылды.';

  @override
  String get scannerDone => 'Дайын';

  @override
  String get scannerAlreadyTitle => 'Бұрын белгіленген';

  @override
  String get scannerAlreadyDescription =>
      'Қатысуыңыз бұрын жазылған. Қайта ештеңе қосылмады.';

  @override
  String get scannerQueuedTitle => 'Желі пайда болғанда жіберіледі';

  @override
  String get scannerQueuedDescription =>
      'Белгі телефонда сақталды және код жарамды кезде байланыс пайда болысымен жіберіледі.';

  @override
  String get scannerOtherEventTitle => 'Бұл код басқа кездесуге тиесілі';

  @override
  String get scannerOtherEventDescription =>
      'Өзіңіз келген кездесу бетін ашып, оның кодын сканерлеңіз.';

  @override
  String get scannerNotYetValidTitle => 'Код әлі жарамды емес';

  @override
  String get scannerExpiredTitle => 'Кодтың мерзімі аяқталды';

  @override
  String get scannerWindowDescription =>
      'Код бастаудан 1 сағат бұрын басталып, аяқталғаннан кейін 2 сағатқа дейін жарамды. Автор сізді өзі белгілей алады.';

  @override
  String get scannerInvalidTitle => 'Бұл Kezin коды емес';

  @override
  String get scannerInvalidDescription =>
      'Автор Kezin қолданбасында көрсететін QR-кодты сканерлеңіз.';

  @override
  String get scannerOrganizerTitle => 'Сіз кездесу авторысыз';

  @override
  String get scannerOrganizerDescription =>
      'Қатысуыңыз кездесу басталғанда автоматты түрде жазылады.';

  @override
  String get scannerNotJoinableTitle => 'Бұл кодпен жазылу мүмкін емес';

  @override
  String get scannerJoinStartedDescription =>
      'Кездесу басталып кетті, сканер арқылы жазылу жабылды. Автор сізді өзі белгілей алады.';

  @override
  String get scannerJoinApprovalDescription =>
      'Бұл кездесуге автордың растауы қажет. Кездесу бетінде сұраныс жіберіңіз.';

  @override
  String get scannerJoinRestrictionDescription =>
      'Бұл кездесу сіздің профильіңізге қолжетімді емес.';

  @override
  String get scannerJoinInvitationDescription =>
      'Бұл жеке кездесу. Оған тек шақыру бойынша жазылуға болады.';

  @override
  String get scannerJoinFullDescription => 'Кездесуде орын қалмады.';

  @override
  String get scannerJoinGenderDescription =>
      'Кездесу бетіндегі жазылу формасында жынысыңызды көрсетіп, қайта сканерлеңіз.';

  @override
  String get scannerUnavailableTitle => 'Белгілеу қолжетімсіз';

  @override
  String get scannerUnavailableDescription =>
      'Қазір бұл кодты осы кездесуге қолдануға болмайды. Автор сізді өзі белгілей алады.';

  @override
  String get scannerErrorTitle => 'Қатысуды белгілеу мүмкін болмады';

  @override
  String get scannerScanAgain => 'Қайта сканерлеу';

  @override
  String get scannerBack => 'Артқа';

  @override
  String get scannerPermissionTitle => 'Камераға рұқсат өшірулі';

  @override
  String get scannerPermissionDescription =>
      'Кодты сканерлеу үшін телефон баптауларында камераға рұқсат беріңіз. Немесе автордан сізді белгілеуін сұраңыз.';

  @override
  String get scannerOpenSettings => 'Баптауларды ашу';

  @override
  String get scannerJoinOfferTitle => 'Сіз әлі қатысушы емессіз';

  @override
  String get scannerJoinOfferDescription =>
      'Кездесуге жазылып, қатысуыңызды бір әрекетпен белгілеңіз.';

  @override
  String get scannerJoinAndCheckIn => 'Жазылу және белгілену';

  @override
  String get scannerCancel => 'Бас тарту';

  @override
  String get scannerJoinedTitle => 'Сіз жазылып, белгілендіңіз';

  @override
  String get scannerJoinedDescription =>
      'Енді сіз кездесу қатысушысысыз, қатысуыңыз жазылды.';

  @override
  String get checkOffTitle => 'Кім болды';

  @override
  String get checkOffOrganizer => 'Автор';

  @override
  String checkOffMarked(int marked, int total) {
    return 'Белгіленді: $marked / $total';
  }

  @override
  String checkOffCame(int came, int total) {
    return 'Келгендер: $came / $total';
  }

  @override
  String get checkOffNotRecorded => 'Қатысу белгіленбеген';

  @override
  String get checkOffReadOnlyHint =>
      'Өзгерістер жабық. Қатысуды түзету үшін модерацияға хабарласыңыз.';

  @override
  String get checkOffDone => 'Дайын';

  @override
  String get checkOffRemoveQrTitle =>
      'QR арқылы қойылған белгіні алу керек пе?';

  @override
  String get checkOffRemoveQrDescription =>
      'Бұл адам кодты сканерлеп, өзін өзі белгілеген. Белгіні алсаңыз, оның қатысу жазбасы жойылады.';

  @override
  String get checkOffRemoveQrConfirm => 'Белгіні алу';

  @override
  String get checkOffRemoveQrCancel => 'Қалдыру';

  @override
  String get checkOffLoadingTitle => 'Тізім жүктелуде';

  @override
  String get checkOffLoadingDescription => 'Бір сәт күтіңіз.';

  @override
  String get checkOffNotOpenTitle => 'Әзірге жабық';

  @override
  String get checkOffNotOpenDescription =>
      'Кімнің келгенін кездесу басталғаннан кейін белгілеуге болады.';

  @override
  String get checkOffUnavailableTitle => 'Тізім қолжетімсіз';

  @override
  String get checkOffUnavailableDescription =>
      'Қатысу тек бас тартылмаған кездесудің авторына көрсетіледі.';

  @override
  String get checkOffOfflineTitle => 'Байланыс жоқ';

  @override
  String get checkOffOfflineDescription =>
      'Кімнің келгенін көру үшін интернетке қосылыңыз.';

  @override
  String get checkOffErrorTitle => 'Тізімді жүктеу мүмкін болмады';

  @override
  String get checkOffRetry => 'Қайталау';

  @override
  String get checkOffBack => 'Артқа';
}
