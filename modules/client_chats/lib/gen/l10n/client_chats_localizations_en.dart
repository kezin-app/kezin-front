// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_chats_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientChatsLocalizationsEn extends ClientChatsLocalizations {
  ClientChatsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatClosed => 'Chat is closed';

  @override
  String get chatMembersOnlyTitle => 'Chat available to participants only';

  @override
  String get chatMembersOnlyDescription =>
      'Join the event to take part in its chat.';

  @override
  String get chatNotFoundTitle => 'Chat not found';

  @override
  String get chatNotFoundDescription => 'This event has no chat.';

  @override
  String get chatLoadFailedTitle => 'Could not load the chat';

  @override
  String get chatLoadFailedDescription =>
      'Check your connection and try again.';

  @override
  String get chatRetryLoad => 'Try again';

  @override
  String get chatEmptyTitle => 'No messages yet';

  @override
  String get chatEmptyDescription => 'Write the first message.';

  @override
  String get chatComposerPlaceholder => 'Write a message';

  @override
  String get chatRateLimited => 'You\'re sending too fast';

  @override
  String chatRestrictedUntil(String date) {
    return 'You can\'t write in chats until $date';
  }

  @override
  String get chatRestricted => 'You can\'t write in chats right now';

  @override
  String get chatLinkWarning => 'Check links before opening';

  @override
  String get chatRetry => 'Not sent — retry';

  @override
  String get chatRemovedMessage => 'Message removed by moderator';

  @override
  String get chatOrganizerLabel => 'Organizer';

  @override
  String get chatOrganizerBlockedBanner =>
      'You\'ve blocked the organizer — you may miss updates';

  @override
  String chatCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get chatNotSent => 'The message was not sent';

  @override
  String get chatReadOnlyNotice => 'The chat has just closed';

  @override
  String get chatMessageReport => 'Report';

  @override
  String chatMessageBlock(String name) {
    return 'Block $name';
  }
}
