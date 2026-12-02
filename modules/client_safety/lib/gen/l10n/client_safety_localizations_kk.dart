// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_safety_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientSafetyLocalizationsKk extends ClientSafetyLocalizations {
  ClientSafetyLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get reportFormTitle => 'Шағымдану';

  @override
  String get reportFormReasonsTitle => 'Не болды?';

  @override
  String reportFormSubjectEvent(String name) {
    return 'Кездесу: $name';
  }

  @override
  String reportFormSubjectUser(String name) {
    return 'Адам: $name';
  }

  @override
  String get reportFormSubjectPlatform => 'Kezin';

  @override
  String get reportFormCommentLabel => 'Пікір';

  @override
  String get reportFormCommentHelper =>
      'Не болғанын сипаттаңыз: 20-дан 1000 таңбаға дейін.';

  @override
  String get reportFormCommentTooShort => 'Кемінде 20 таңба жазыңыз.';

  @override
  String get reportFormScreenshots => 'Скриншот қосу, 3-ке дейін';

  @override
  String reportFormScreenshotRemove(int index) {
    return '$index-скриншотты жою';
  }

  @override
  String get reportFormOffline => 'Бұл офлайн кездесуде болды';

  @override
  String get reportFormOfflineDate => 'Кездесу күні';

  @override
  String get reportFormOfflineDateConfirm => 'Таңдау';

  @override
  String get reportFormContact => 'Kezin менімен байланыса алады';

  @override
  String get reportFormNoteDefault => 'Артық жеке деректерді қоспаңыз.';

  @override
  String get reportFormNoteOffline =>
      'Егер бұл офлайн кездесуде болса, екінші адам кімнің шағымданғанын болжауы мүмкін.';

  @override
  String get reportFormEmergencyTitle =>
      'Қазір қауіп төніп тұрса, 112-ге қоңырау шалыңыз.';

  @override
  String get reportFormEmergencyAction => '112-ге қоңырау шалу';

  @override
  String get reportFormSubmit => 'Шағымды жіберу';

  @override
  String get reportFormCancel => 'Бас тарту';

  @override
  String get reportFormLoadingTitle => 'Форма жүктелуде';

  @override
  String get reportFormLoadingDescription => 'Бір минут.';

  @override
  String get reportFormErrorTitle => 'Форма ашылмады';

  @override
  String get reportFormOfflineTitle => 'Байланыс жоқ';

  @override
  String get reportFormRetry => 'Қайталау';

  @override
  String get reportFormErrorOwnContent => 'Өз мазмұныңызға шағымдана алмайсыз.';

  @override
  String get reportFormErrorTargetNotFound =>
      'Бұл енді қолжетімді емес, сондықтан шағымдану мүмкін емес.';

  @override
  String get reportFormErrorCategory =>
      'Бұл себеп шағымданып отырған нәрсеге сәйкес келмейді. Басқасын таңдаңыз.';

  @override
  String get reportFormErrorGeneric => 'Шағым жіберілмеді. Қайта көріңіз.';

  @override
  String get reportFormQueued =>
      'Байланыс жоқ. Шағым сақталды және желі пайда болғанда жіберіледі.';

  @override
  String get reportSentTitle => 'Шағым жіберілді';

  @override
  String get reportSentBody => 'Модератор қарап, сізге жауап береді.';

  @override
  String reportSentDetails(String number, String date) {
    return 'Өтініш $number · жауап $date дейін';
  }

  @override
  String get reportSentExistingTitle => 'Сіз бұған бұрын шағымдандыңыз';

  @override
  String get reportSentExistingBody =>
      'Бұрынғы шағымыңыз бізде бар, жаңа өтініш ашылмады.';

  @override
  String get reportSentDone => 'Дайын';

  @override
  String reportQueuedSentSnackbar(String number) {
    return 'Шағымыңыз қабылданды. Өтініш $number.';
  }

  @override
  String get guestComplaintTitle => 'Шағымдану';

  @override
  String get guestComplaintIntro =>
      'Кірмей-ақ шағымдана аласыз. Мәліметтерді осында жазыңыз немесе хат жіберіңіз.';

  @override
  String guestComplaintWrite(String email) {
    return '$email мекенжайына жазу';
  }

  @override
  String get guestComplaintEmailLabel => 'Жауап алатын e-mail';

  @override
  String get guestComplaintEmailInvalid => 'Дұрыс e-mail енгізіңіз.';

  @override
  String get guestComplaintSubmit => 'Өтінішті жіберу';

  @override
  String get guestComplaintOffline =>
      'Байланыс жоқ. Өтініш жіберілмеді. Желі пайда болғанда қайта көріңіз.';

  @override
  String get guestComplaintSentTitle => 'Өтініш тіркелді';

  @override
  String guestComplaintSentBody(String email) {
    return 'Өтініш нөмірі бар жауап $email мекенжайына келеді.';
  }
}
