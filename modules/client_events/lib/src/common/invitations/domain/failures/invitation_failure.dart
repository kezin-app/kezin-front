import 'package:core/core.dart';

/// Why the server refused an invitations action (BRQ-07 error codes).
enum InvitationFailureReason {
  /// `EVENT_NOT_FOUND`.
  eventUnavailable,

  /// `NOT_EVENT_ORGANIZER`.
  notOrganizer,

  /// `PRIVATE_LINK_PUBLIC_EVENT` or `EVENT_NOT_INVITABLE`: the event has no
  /// private link or takes no invitations (a Public, started, Completed or
  /// Cancelled event).
  notInvitable,

  /// `EVENT_ALREADY_STARTED`.
  eventStarted,

  /// `PRIVATE_LINK_ALREADY_ACTIVE`: another device created it; the screen
  /// reloads.
  linkAlreadyActive,

  /// `PRIVATE_LINK_NOT_FOUND`.
  linkNotFound,

  /// `PRIVATE_LINK_INVALID`: revoked, replaced, expired, used up, the event
  /// started or is frozen (BRQ-07 A3, AC5).
  linkInvalid,

  /// `INVITATION_COOLDOWN_ACTIVE`: inviting is restricted after spam reports
  /// (BRQ-07 A6, AC8); `details.blocked_until` is the end.
  cooldownActive,

  /// `INVITATION_DAILY_LIMIT_REACHED`: the batch exceeds the remaining daily
  /// invitations (A5, AC7); `details.retry_at` is the next day.
  dailyLimitReached,

  /// `INVITATION_NOT_FOUND` or `INVITATION_NOT_ACTIVE`: the invitation is
  /// gone already (declined, reported, accepted or the event started).
  invitationGone,

  /// `PRIVATE_LINK_EXPIRY_INVALID`.
  expiryInvalid,

  /// `PRIVATE_LINK_MAX_USES_BELOW_USES`.
  maxUsesBelowUses,
}

/// A refusal of an invitations action, typed by `details.error_code`.
final class InvitationFailure extends Failure {
  const InvitationFailure({
    required this.reason,
    required super.source,
    super.details,
  });

  final InvitationFailureReason reason;

  @override
  List<Object?> get props => [...super.props, reason];
}
