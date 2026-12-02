import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The one [ChatUnreadTracker] of the app: the chat module feeds it, the
/// client app, the event page and the chat read it (Story 109.3).
@module
abstract class ChatUnreadModule {
  @lazySingleton
  ChatUnreadTracker chatUnreadTracker() => ChatUnreadTracker();
}
