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

  @override
  String get safetyLoadingTitle => 'Жүктелуде';

  @override
  String get safetyErrorTitle => 'Жүктеу мүмкін болмады';

  @override
  String get caseTitle => 'Сіздің шағымыңыз';

  @override
  String caseNumber(String number) {
    return 'Өтініш $number';
  }

  @override
  String caseDeadline(String date) {
    return 'Жауап $date дейін';
  }

  @override
  String get caseTimeline => 'Қарау барысы';

  @override
  String get caseReply => 'Жауап';

  @override
  String get caseAppeal => 'Шағымдану';

  @override
  String get caseStatusReceived => 'Қабылданды';

  @override
  String get caseStatusInReview => 'Қаралуда';

  @override
  String get caseStatusAnswered => 'Жауап берілді';

  @override
  String get caseStatusAppealed => 'Апелляция берілді';

  @override
  String get caseStatusClosed => 'Жабылды';

  @override
  String get caseStatusOther => 'Жаңартылды';

  @override
  String get caseOutcomeActionTaken => 'Шара қабылданды';

  @override
  String get caseOutcomeNoViolation => 'Бұзушылық табылмады';

  @override
  String get appealOutcomeUpheld => 'Апелляция қанағаттандырылды';

  @override
  String get appealOutcomeRejected => 'Апелляция қабылданбады';

  @override
  String get appealOutcomeResolved => 'Апелляция қаралды';

  @override
  String get decisionTitle => 'Сіз туралы шешім';

  @override
  String get decisionRule => 'Ереже';

  @override
  String get decisionFacts => 'Неге сүйенеді';

  @override
  String decisionDecidedOn(String date) {
    return 'Шешім $date қабылданды';
  }

  @override
  String decisionEndsOn(String date) {
    return '$date дейін қолданылады';
  }

  @override
  String decisionAppealUntil(String date) {
    return '$date дейін апелляция беруге болады.';
  }

  @override
  String get appealTitle => 'Апелляция';

  @override
  String get appealIntro =>
      'Шешімді адам қайта қарайды. Түсініктеме қосуға болады.';

  @override
  String get appealTextLabel => 'Түсініктеме (міндетті емес)';

  @override
  String get appealTextHelper =>
      'Мәтін қоссаңыз, 20-дан 1000 таңбаға дейін жазыңыз.';

  @override
  String get appealSubmit => 'Апелляцияны жіберу';

  @override
  String get appealSentTitle => 'Апелляция жіберілді';

  @override
  String get appealSentBody =>
      'Оны адам қарайды, нәтижені себептерімен «Менің өтініштерімнен» көресіз.';

  @override
  String get appealErrorWindowClosed => 'Апелляция беру мерзімі өтті.';

  @override
  String get appealErrorAlreadyFiled => 'Сіз бұған апелляция бердіңіз.';

  @override
  String get appealErrorNotAllowed => 'Бұған апелляция беруге болмайды.';

  @override
  String get appealErrorOffline => 'Байланыс жоқ. Апелляция жіберілмеді.';

  @override
  String get caseOpenReply => 'Жауапты ашу';

  @override
  String get blockScreenTitle => 'Бұғаттау';

  @override
  String get blockConfirmTitle => 'Бұл адамды бұғаттайсыз ба?';

  @override
  String get blockEffects =>
      'Ол сіздің кездесулеріңізді көрмейді, оларға сілтемелерді аша алмайды, қосыла алмайды, сізді шақыра немесе сізге жаза алмайды. Оның хабарламалары сіз үшін жасырылады. Оған бұл туралы айтылмайды.';

  @override
  String get blockConfirm => 'Бұғаттау';

  @override
  String get blockedTitle => 'Адам бұғатталды';

  @override
  String get blockedBody =>
      'Ол енді сізбен және кездесулеріңізбен байланыса алмайды. Бұғаттан баптаулардан шығаруға болады.';

  @override
  String get blockAlsoReport => 'Шағымдану да';

  @override
  String blockSnackbar(String name) {
    return '$name бұғатталды';
  }

  @override
  String get blockUndo => 'Болдырмау';

  @override
  String get blockErrorNotAllowed => 'Бұл адамды бұғаттауға болмайды.';

  @override
  String get blockErrorSelf => 'Өзіңізді бұғаттай алмайсыз.';

  @override
  String get blockErrorNotFound => 'Бұл адам енді қолжетімді емес.';

  @override
  String get blockErrorOffline => 'Байланыс жоқ. Бұғаттау үшін желі керек.';

  @override
  String get blockErrorGeneric => 'Болмады. Қайта көріңіз.';

  @override
  String get blockedUsersTitle => 'Бұғатталғандар';

  @override
  String get blockedUsersEmptyTitle => 'Бұғатталғандар жоқ';

  @override
  String get blockedUsersEmptyDescription =>
      'Сіз бұғаттаған адамдар осында көрінеді.';

  @override
  String get blockedUsersUnblock => 'Бұғаттан шығару';

  @override
  String get reportFormAlsoBlock => 'Пайдаланушыны да бұғаттау';

  @override
  String get reportSentBlocked => 'Адам да бұғатталды.';

  @override
  String get automatedDecisionTitle => 'Автоматты шектеу';

  @override
  String automatedDecisionAppliedOn(String date) {
    return 'Қолданылды: $date';
  }

  @override
  String automatedDecisionLiftedOn(String date) {
    return 'Алынды: $date';
  }

  @override
  String get automatedDecisionWhatChanged => 'Не өзгерді';

  @override
  String get automatedDecisionWhy => 'Неге';

  @override
  String get automatedDecisionHowToLift => 'Қалай алынады';

  @override
  String get automatedDecisionAppeal => 'Сіздің апелляцияңыз';

  @override
  String get automatedDecisionReviewNote =>
      'Апелляцияны адам 3 жұмыс күні ішінде қарайды.';

  @override
  String get automatedDecisionOpenAppeal => 'Апелляцияны ашу';

  @override
  String get appealAutomatedIntro =>
      'Бұл автоматты шешімді адам 3 жұмыс күні ішінде қайта қарайды. Түсініктеме қосуға болады.';

  @override
  String get reportFormDepicted =>
      'Осы фотодағы адам менмін және жариялауға қарсымын';

  @override
  String get reportFormDepictedDescription =>
      'Модератор қарап жатқанда фото бәріне жасырылады.';

  @override
  String get reportSentPhotoHidden =>
      'Қарау аяқталғанша фото бәріне жасырылды.';
}
