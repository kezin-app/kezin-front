import 'package:core/core.dart';

/// Why the chat refused (contract error codes of `chats_*`).
enum ChatFailureReason {
  /// `CHAT_NOT_FOUND`: no chat for this event.
  notFound,

  /// `CHAT_MEMBERS_ONLY`: not a member (BRQ-09 A1, A2, AC2, AC4).
  membersOnly,

  /// `CHAT_READ_ONLY`: the chat closed meanwhile (R3, AC5).
  readOnly,

  /// `CHAT_RATE_LIMITED`: more than 10 messages a minute (A6, AC6).
  rateLimited,

  /// `CHAT_MESSAGE_INVALID_LENGTH`: blank or over 2 000 characters (A5).
  invalidLength,

  /// `ACCOUNT_SUSPENDED` / `ACCOUNT_BANNED`: no writing until
  /// `blocked_until` (A7).
  restricted,
}

final class ChatFailure extends Failure {
  const ChatFailure({
    required this.reason,
    required super.source,
    super.details,
  });

  final ChatFailureReason reason;

  /// When writing is possible again, from the server's `retry_at` or
  /// `blocked_until`.
  DateTime? get until => details?.retryAt ?? details?.blockedUntil;

  @override
  List<Object?> get props => [...super.props, reason];
}
