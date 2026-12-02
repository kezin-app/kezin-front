import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:core/core.dart';

/// Maps the refusals of the `chats_*` operations to [ChatFailure] by
/// `details.error_code`; any other failure stays as it is.
extension ChatFailureMapper on Failure {
  Failure toChatFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    final reason = switch (details.errorCode) {
      'CHAT_NOT_FOUND' => ChatFailureReason.notFound,
      'CHAT_MEMBERS_ONLY' => ChatFailureReason.membersOnly,
      'CHAT_READ_ONLY' => ChatFailureReason.readOnly,
      'CHAT_RATE_LIMITED' => ChatFailureReason.rateLimited,
      'CHAT_MESSAGE_INVALID_LENGTH' => ChatFailureReason.invalidLength,
      'ACCOUNT_SUSPENDED' || 'ACCOUNT_BANNED' => ChatFailureReason.restricted,
      _ => null,
    };
    if (reason == null) return failure;
    return ChatFailure(
      reason: reason,
      source: failure.source,
      details: details,
    );
  }
}
