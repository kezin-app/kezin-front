import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/pending_chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/pending_message_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/rules/chat_text_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

class SendChatMessageParams extends Equatable {
  const SendChatMessageParams({
    required this.chatId,
    required this.text,
    this.clientMessageId,
  });

  final String chatId;
  final String text;

  /// Set when a failed message is retried: the same key, so the server stores
  /// it once.
  final String? clientMessageId;

  @override
  List<Object?> get props => [chatId, text, clientMessageId];
}

/// What a send leaves: the key of the attempt and the stored message, or the
/// failure with the key the message stays under.
class SendChatMessageOutcome extends Equatable {
  const SendChatMessageOutcome({required this.clientMessageId, this.stored});

  final String clientMessageId;
  final ChatUserMessage? stored;

  @override
  List<Object?> get props => [clientMessageId, stored];
}

/// Sends a message (BRQ-09 S1 step 2, A4-A6): checks the text, keeps it on
/// the device while it is on its way, sends it with its `Idempotency-Key` and
/// drops the local copy once the server stored it.
///
/// A failure that a retry can fix (no network, timeout, a busy server, the
/// rate limit) leaves the copy so the message shows as "not sent - retry"
/// and survives a restart. A refusal that no retry fixes (the chat closed,
/// the user left, invalid text, a restriction) drops it.
@lazySingleton
class SendChatMessageUseCase
    extends UseCase<SendChatMessageOutcome, SendChatMessageParams> {
  SendChatMessageUseCase(this._chats, this._pending);

  final ChatRepository _chats;
  final PendingMessageRepository _pending;

  @override
  FutureEither<SendChatMessageOutcome> call(
    SendChatMessageParams params,
  ) async {
    final text = ChatTextRules.normalize(params.text);
    if (!ChatTextRules.isSendable(text)) {
      return const Left(
        ChatFailure(
          reason: ChatFailureReason.invalidLength,
          source: 'SendChatMessageUseCase',
        ),
      );
    }
    final key = params.clientMessageId ?? const Uuid().v4();
    // The device copy only serves a retry: a failed save or remove does not
    // stop the send.
    await _pending.save(
      PendingChatMessage(
        clientMessageId: key,
        chatId: params.chatId,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    final result = await _chats.sendMessage(
      params.chatId,
      clientMessageId: key,
      text: text,
    );
    return result.fold(
      (failure) async {
        if (!_isRetryable(failure)) await _pending.remove(key);
        return Left<Failure, SendChatMessageOutcome>(failure);
      },
      (message) async {
        await _pending.remove(key);
        return Right<Failure, SendChatMessageOutcome>(
          SendChatMessageOutcome(clientMessageId: key, stored: message),
        );
      },
    );
  }

  static bool _isRetryable(Failure failure) {
    if (failure is ChatFailure) {
      return failure.reason == ChatFailureReason.rateLimited;
    }
    return failure is NoConnectionFailure ||
        failure is TimeoutFailure ||
        failure is ServiceUnavailableFailure ||
        failure is RequestFailedFailure ||
        failure.details?.errorCode == 'IDEMPOTENCY_KEY_IN_PROGRESS';
  }
}
