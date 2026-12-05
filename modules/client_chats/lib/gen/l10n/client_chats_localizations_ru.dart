// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_chats_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientChatsLocalizationsRu extends ClientChatsLocalizations {
  ClientChatsLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get chatTitle => 'Чат';

  @override
  String get chatClosed => 'Чат закрыт';

  @override
  String get chatMembersOnlyTitle => 'Чат доступен только участникам';

  @override
  String get chatMembersOnlyDescription =>
      'Присоединитесь к встрече, чтобы участвовать в её чате.';

  @override
  String get chatNotFoundTitle => 'Чат не найден';

  @override
  String get chatNotFoundDescription => 'У этой встречи нет чата.';

  @override
  String get chatLoadFailedTitle => 'Не удалось загрузить чат';

  @override
  String get chatLoadFailedDescription =>
      'Проверьте соединение и повторите попытку.';

  @override
  String get chatRetryLoad => 'Повторить';

  @override
  String get chatEmptyTitle => 'Сообщений пока нет';

  @override
  String get chatEmptyDescription => 'Напишите первое сообщение.';

  @override
  String get chatComposerPlaceholder => 'Написать сообщение';

  @override
  String get chatRateLimited => 'Вы отправляете слишком быстро';

  @override
  String chatRestrictedUntil(String date) {
    return 'Вы не можете писать в чатах до $date';
  }

  @override
  String get chatRestricted => 'Сейчас вы не можете писать в чатах';

  @override
  String get chatLinkWarning => 'Проверяйте ссылки перед открытием';

  @override
  String get chatRetry => 'Не отправлено — повторить';

  @override
  String get chatRemovedMessage => 'Сообщение удалено модератором';

  @override
  String get chatOrganizerLabel => 'Организатор';

  @override
  String get chatOrganizerBlockedBanner =>
      'Вы заблокировали организатора — можете пропустить обновления';

  @override
  String chatCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get chatNotSent => 'Сообщение не отправлено';

  @override
  String get chatReadOnlyNotice => 'Чат только что закрылся';

  @override
  String get chatMessageReport => 'Пожаловаться';

  @override
  String chatMessageBlock(String name) {
    return 'Заблокировать: $name';
  }
}
