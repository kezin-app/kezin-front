import 'package:client_chats/src/features/event_chat/domain/repositories/pending_message_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Drops a message that was never sent, after a refusal no retry fixes.
@lazySingleton
class DiscardPendingMessageUseCase extends UseCase<Unit, String> {
  DiscardPendingMessageUseCase(this._pending);

  final PendingMessageRepository _pending;

  @override
  FutureEither<Unit> call(String clientMessageId) =>
      _pending.remove(clientMessageId);
}
