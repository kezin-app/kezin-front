import 'package:client_feed/gen/assets.gen.dart';
import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientFeedContextX on BuildContext {
  ClientFeedLocalizations get l10n => ClientFeedLocalizations.of(this);

  $AssetsClientFeedGen get assets => Assets.clientFeed;
}
