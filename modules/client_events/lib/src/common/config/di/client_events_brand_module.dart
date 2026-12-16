import 'package:brand/brand.dart';
import 'package:client_events/src/common/config/constants/client_events_names.dart';
import 'package:injectable/injectable.dart';

/// The brand values the use cases of the module need, registered under a name
/// so a use case takes the value as a constructor argument and a test passes
/// its own.
@module
abstract class ClientEventsBrandModule {
  /// The public web address of the product, without a trailing slash: the
  /// host of the event links `/{lang}/e/{eventId}` (Q-INVITATIONS-2).
  @Named(publicWebUrlName)
  String get publicWebUrl => BrandConfig.webUrl;
}
