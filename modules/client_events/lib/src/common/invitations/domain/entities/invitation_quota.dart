import 'package:equatable/equatable.dart';

/// The caller's own invitation restriction after spam reports (BRQ-07 A6,
/// AC8); never names reporters.
class InvitationCooldown extends Equatable {
  const InvitationCooldown({
    required this.reason,
    required this.until,
    required this.appealable,
    required this.decisionId,
  });

  final String reason;
  final DateTime until;
  final bool appealable;

  /// The decision the Appeal action files an appeal on.
  final String decisionId;

  @override
  List<Object?> get props => [reason, until, appealable, decisionId];
}

/// What is left of the day's invitations after sending (BRQ-07 R5).
class InvitationSendResult extends Equatable {
  const InvitationSendResult({
    required this.remainingToday,
    required this.resetsAt,
  });

  final int remainingToday;
  final DateTime resetsAt;

  @override
  List<Object?> get props => [remainingToday, resetsAt];
}

/// The daily invitation quota and the caller's own cooldown (BRQ-07 R5, A5,
/// A6).
class InvitationQuota extends Equatable {
  const InvitationQuota({
    required this.dailyLimit,
    required this.remainingToday,
    required this.resetsAt,
    this.cooldown,
  });

  final int dailyLimit;
  final int remainingToday;
  final DateTime resetsAt;
  final InvitationCooldown? cooldown;

  /// Inviting is open: no cooldown and a remaining invitation.
  bool get canInvite => cooldown == null && remainingToday > 0;

  @override
  List<Object?> get props => [dailyLimit, remainingToday, resetsAt, cooldown];
}
