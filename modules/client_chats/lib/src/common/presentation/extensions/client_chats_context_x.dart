import 'package:client_chats/gen/assets.gen.dart';
import 'package:client_chats/gen/l10n/client_chats_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientChatsContextX on BuildContext {
  ClientChatsLocalizations get l10n => ClientChatsLocalizations.of(this);

  $AssetsClientChatsGen get assets => Assets.clientChats;
}
