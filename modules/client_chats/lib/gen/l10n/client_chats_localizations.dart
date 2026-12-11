// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_chats_localizations_en.dart';
import 'client_chats_localizations_kk.dart';
import 'client_chats_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientChatsLocalizations
/// returned by `ClientChatsLocalizations.of(context)`.
///
/// Applications need to include `ClientChatsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_chats_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientChatsLocalizations.localizationsDelegates,
///   supportedLocales: ClientChatsLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ClientChatsLocalizations.supportedLocales
/// property.
abstract class ClientChatsLocalizations {
  ClientChatsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientChatsLocalizations of(BuildContext context) {
    return Localizations.of<ClientChatsLocalizations>(
      context,
      ClientChatsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientChatsLocalizations> delegate =
      _ClientChatsLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatClosed.
  ///
  /// In en, this message translates to:
  /// **'Chat is closed'**
  String get chatClosed;

  /// No description provided for @chatMembersOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat available to participants only'**
  String get chatMembersOnlyTitle;

  /// No description provided for @chatMembersOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Join the event to take part in its chat.'**
  String get chatMembersOnlyDescription;

  /// No description provided for @chatNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat not found'**
  String get chatNotFoundTitle;

  /// No description provided for @chatNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'This event has no chat.'**
  String get chatNotFoundDescription;

  /// No description provided for @chatLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the chat'**
  String get chatLoadFailedTitle;

  /// No description provided for @chatLoadFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get chatLoadFailedDescription;

  /// No description provided for @chatRetryLoad.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get chatRetryLoad;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Write the first message.'**
  String get chatEmptyDescription;

  /// No description provided for @chatComposerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatComposerPlaceholder;

  /// No description provided for @chatRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You\'re sending too fast'**
  String get chatRateLimited;

  /// No description provided for @chatRestrictedUntil.
  ///
  /// In en, this message translates to:
  /// **'You can\'t write in chats until {date}'**
  String chatRestrictedUntil(String date);

  /// No description provided for @chatLinkWarning.
  ///
  /// In en, this message translates to:
  /// **'Check links before opening'**
  String get chatLinkWarning;

  /// No description provided for @chatRetry.
  ///
  /// In en, this message translates to:
  /// **'Not sent — retry'**
  String get chatRetry;

  /// No description provided for @chatRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Message removed by moderator'**
  String get chatRemovedMessage;

  /// No description provided for @chatOrganizerLabel.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get chatOrganizerLabel;

  /// No description provided for @chatOrganizerBlockedBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'ve blocked the organizer — you may miss updates'**
  String get chatOrganizerBlockedBanner;

  /// No description provided for @chatCounter.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String chatCounter(int count, int max);

  /// No description provided for @chatNotSent.
  ///
  /// In en, this message translates to:
  /// **'The message was not sent'**
  String get chatNotSent;

  /// No description provided for @chatReadOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'The chat has just closed'**
  String get chatReadOnlyNotice;

  /// No description provided for @chatMessageReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatMessageReport;

  /// No description provided for @chatMessageBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String chatMessageBlock(String name);

  /// Name of the open-chat pending action in the sentence "Continue with <action>?" (BRQ-09 AC3).
  ///
  /// In en, this message translates to:
  /// **'opening the chat'**
  String get pendingActionOpenChat;
}

class _ClientChatsLocalizationsDelegate
    extends LocalizationsDelegate<ClientChatsLocalizations> {
  const _ClientChatsLocalizationsDelegate();

  @override
  Future<ClientChatsLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientChatsLocalizations>(
      lookupClientChatsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientChatsLocalizationsDelegate old) => false;
}

ClientChatsLocalizations lookupClientChatsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientChatsLocalizationsEn();
    case 'kk':
      return ClientChatsLocalizationsKk();
    case 'ru':
      return ClientChatsLocalizationsRu();
  }

  throw FlutterError(
    'ClientChatsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
