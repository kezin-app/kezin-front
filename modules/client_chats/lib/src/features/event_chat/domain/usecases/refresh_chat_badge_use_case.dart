import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the My events tab badge, the unread chat messages over all events
/// (`plans_get_badge`, BRQ-08 R7), into the [ChatUnreadTracker]. The client
/// app calls it after sign-in and when it returns to the foreground. A failed
/// read keeps the last total.
@lazySingleton
class RefreshChatBadgeUseCase extends UseCase<int, NoParams> {
  RefreshChatBadgeUseCase(this._chats, this._unread);

  final ChatRepository _chats;
  final ChatUnreadTracker _unread;

  @override
  FutureEither<int> call(NoParams params) async {
    final result = await _chats.getUnreadTotal();
    result.fold((_) {}, _unread.setTotal);
    return result;
  }
}
