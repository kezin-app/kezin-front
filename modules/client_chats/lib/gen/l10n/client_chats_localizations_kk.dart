// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_chats_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientChatsLocalizationsKk extends ClientChatsLocalizations {
  ClientChatsLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get chatTitle => 'Чат';

  @override
  String get chatClosed => 'Чат жабық';

  @override
  String get chatMembersOnlyTitle => 'Чат тек қатысушыларға қолжетімді';

  @override
  String get chatMembersOnlyDescription =>
      'Чатқа қатысу үшін кездесуге қосылыңыз.';

  @override
  String get chatNotFoundTitle => 'Чат табылмады';

  @override
  String get chatNotFoundDescription => 'Бұл кездесуде чат жоқ.';

  @override
  String get chatLoadFailedTitle => 'Чатты жүктеу мүмкін болмады';

  @override
  String get chatLoadFailedDescription =>
      'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get chatRetryLoad => 'Қайталау';

  @override
  String get chatEmptyTitle => 'Әзірге хабарлама жоқ';

  @override
  String get chatEmptyDescription => 'Алғашқы хабарламаны жазыңыз.';

  @override
  String get chatComposerPlaceholder => 'Хабарлама жазу';

  @override
  String get chatRateLimited => 'Сіз тым жылдам жіберіп жатырсыз';

  @override
  String chatRestrictedUntil(String date) {
    return '$date дейін чаттарға жаза алмайсыз';
  }

  @override
  String get chatRestricted => 'Қазір чаттарға жаза алмайсыз';

  @override
  String get chatLinkWarning => 'Ашар алдында сілтемелерді тексеріңіз';

  @override
  String get chatRetry => 'Жіберілмеді — қайталау';

  @override
  String get chatRemovedMessage => 'Хабарламаны модератор жойды';

  @override
  String get chatOrganizerLabel => 'Ұйымдастырушы';

  @override
  String get chatOrganizerBlockedBanner =>
      'Сіз ұйымдастырушыны бұғаттадыңыз — жаңартуларды жіберіп алуыңыз мүмкін';

  @override
  String chatCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get chatNotSent => 'Хабарлама жіберілмеді';

  @override
  String get chatReadOnlyNotice => 'Чат жаңа ғана жабылды';

  @override
  String get chatMessageReport => 'Шағымдану';

  @override
  String chatMessageBlock(String name) {
    return 'Бұғаттау: $name';
  }
}
