// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_moderation_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminModerationLocalizationsKk extends AdminModerationLocalizations {
  AdminModerationLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get queueTitle => 'Модерация кезегі';

  @override
  String get queueTableLabel => 'Модерация кезегі';

  @override
  String get queueRefresh => 'Жаңарту';

  @override
  String get queueFilters => 'Сүзгілер';

  @override
  String queueFiltersWithCount(int count) {
    return 'Сүзгілер ($count)';
  }

  @override
  String get queueFiltersSubtitle => 'Кезекті тарылту';

  @override
  String get queueFiltersReset => 'Тазалау';

  @override
  String get queueFiltersApply => 'Қолдану';

  @override
  String get queueFiltersClose => 'Сүзгілерді жабу';

  @override
  String get queueFilterAll => 'Барлығы';

  @override
  String get queueFilterItemKind => 'Элемент';

  @override
  String get queueFilterCaseKind => 'Өтініш түрі';

  @override
  String get queueFilterSeverity => 'Маңыздылығы';

  @override
  String get queueFilterStatus => 'Күйі';

  @override
  String get queueFilterAssignee => 'Орындаушы';

  @override
  String get queueFilterAssigneeAnyone => 'Кез келген';

  @override
  String get queueFilterAssigneeMe => 'Маған тағайындалған';

  @override
  String get queueFilterAssigneeUnassigned => 'Тағайындалмаған';

  @override
  String get queueFilterOverdueOnly => 'Тек мерзімі өткендер';

  @override
  String get queueColumnCase => 'Өтініш';

  @override
  String get queueColumnKind => 'Түрі';

  @override
  String get queueColumnTarget => 'Нысан';

  @override
  String get queueColumnCategory => 'Санат';

  @override
  String get queueColumnSeverity => 'Маңыздылығы';

  @override
  String get queueColumnStatus => 'Күйі';

  @override
  String get queueColumnReports => 'Шағым';

  @override
  String get queueColumnAssignee => 'Орындаушы';

  @override
  String get queueColumnLegalDeadline => 'Заңды мерзім';

  @override
  String get queueColumnTargetDeadline => 'Мақсатты мерзім';

  @override
  String get queueEmptyValue => '-';

  @override
  String get queueNoCaseNumber => 'Нөмірсіз';

  @override
  String get queueUnassigned => 'Тағайындалмаған';

  @override
  String get queueNoCategory => 'Санатсыз';

  @override
  String get queueNoSeverity => 'Берілмеген';

  @override
  String get queueItemCase => 'Өтініш';

  @override
  String get queueItemCaseGroup => 'Өтініштер тобы';

  @override
  String get queueItemInvitationFile => 'Шақырулар файлы';

  @override
  String get queueKindReport => 'Шағым';

  @override
  String get queueKindAppeal => 'Апелляция';

  @override
  String get queueKindGuestComplaint => 'Қонақтың шағымы';

  @override
  String get queueKindEventReview => 'Кездесуді тексеру';

  @override
  String get queueKindStaffReport => 'Қызметкердің өтініші';

  @override
  String get queueTargetEvent => 'Кездесу';

  @override
  String get queueTargetUser => 'Пайдаланушы';

  @override
  String get queueTargetAvatar => 'Аватар';

  @override
  String get queueTargetCoverPhoto => 'Мұқаба';

  @override
  String get queueTargetMessage => 'Хабарлама';

  @override
  String get queueTargetInvitation => 'Шақыру';

  @override
  String get queueTargetPlatform => 'Платформа';

  @override
  String get queueTargetPhoto => 'Фото';

  @override
  String get queueStatusReceived => 'Алынды';

  @override
  String get queueStatusTriaged => 'Қаралды';

  @override
  String get queueStatusDecided => 'Шешілді';

  @override
  String get queueStatusAnswered => 'Жауап берілді';

  @override
  String get queueStatusAppealed => 'Шағымданылды';

  @override
  String get queueStatusClosed => 'Жабылды';

  @override
  String get queueDeadlineOverdue => 'Мерзімі өтті';

  @override
  String get queueDeadlineAlerted => 'Уақыттың 80 % жұмсалды';

  @override
  String queueDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күннен кейін',
      one: '$count күннен кейін',
    );
    return '$_temp0';
  }

  @override
  String queueDueInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сағаттан кейін',
      one: '$count сағаттан кейін',
    );
    return '$_temp0';
  }

  @override
  String queueDueInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуттан кейін',
      one: '$count минуттан кейін',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күнге кешіктірілді',
      one: '$count күнге кешіктірілді',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сағатқа кешіктірілді',
      one: '$count сағатқа кешіктірілді',
    );
    return '$_temp0';
  }

  @override
  String queueOverdueMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минутқа кешіктірілді',
      one: '$count минутқа кешіктірілді',
    );
    return '$_temp0';
  }

  @override
  String get queueEmptyTitle => 'Кезек бос';

  @override
  String get queueEmptyDescription =>
      'Ашық өтініштер жоқ. Жаңа шағымдар осында шығады.';

  @override
  String get queueEmptyFilteredDescription =>
      'Бұл сүзгілерге ештеңе сәйкес келмейді.';

  @override
  String get queueErrorTitle => 'Кезекті жүктеу мүмкін болмады';

  @override
  String get queueErrorDescription =>
      'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get queueOfflineTitle => 'Байланыс жоқ';

  @override
  String get queueOfflineDescription =>
      'Интернет байланысын тексеріп, қайталап көріңіз.';

  @override
  String get queueRetry => 'Қайталау';

  @override
  String queuePagination(int page, int pages) {
    return '$pages беттің $page-беті';
  }

  @override
  String get queueOpenUnavailable => 'Өтінішті ашу әзірге мүмкін емес.';

  @override
  String get queueCategoryR1 => 'R1 · Қауіп немесе қауіпті мінез-құлық';

  @override
  String get queueCategoryR2 => 'R2 · Кәмелетке толмағанына күдік';

  @override
  String get queueCategoryR3 => 'R3 · Жыныстық мазмұн немесе ұсыныс';

  @override
  String get queueCategoryR4 => 'R4 · Алаяқтық, жасырын ақша, фишинг';

  @override
  String get queueCategoryR5 => 'R5 · Заңсыз мазмұн';

  @override
  String get queueCategoryR6 => 'R6 · Қудалау немесе қорлау';

  @override
  String get queueCategoryR7 => 'R7 · Кемсіту';

  @override
  String get queueCategoryR8 => 'R8 · Шектелген жарнама';

  @override
  String get queueCategoryR9 =>
      'R9 · Ұйымдастырушы келмеді немесе кездесу картаға сәйкес емес';

  @override
  String get queueCategoryR10 => 'R10 · Қатысушының жүйелі түрде келмеуі';

  @override
  String get queueCategoryR11 => 'R11 · Спам';

  @override
  String get queueCategoryR12 => 'R12 · Басқа адам болып көрсету';

  @override
  String get queueCategoryR13 => 'R13 · Менің суретім келісімсіз';

  @override
  String get queueCategoryR14 => 'R14 · Саяси жиын';

  @override
  String get queueCategoryR15 => 'R15 · Платформаның әрекеті';

  @override
  String get queueCategoryR16 => 'R16 · Басқа';

  @override
  String get queueCategoryR17 =>
      'R17 · Жыныстық мақсаттағы немесе танысуға арналған кездесу';
}
