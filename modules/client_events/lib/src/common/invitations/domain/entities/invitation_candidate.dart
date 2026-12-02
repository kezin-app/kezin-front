import 'package:equatable/equatable.dart';

/// A Kezin user found by display name (BRQ-07 S4 step 1, R8). Public identity
/// only; no other identifier exists.
class InvitationCandidate extends Equatable {
  const InvitationCandidate({
    required this.userId,
    required this.displayName,
    required this.alreadyMember,
    required this.alreadyInvited,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
  final bool alreadyMember;

  /// Already invited by the caller; no status beyond that (R9).
  final bool alreadyInvited;

  /// Members and people already invited are shown but cannot be selected.
  bool get selectable => !alreadyMember && !alreadyInvited;

  @override
  List<Object?> get props => [
    userId,
    displayName,
    avatarUrl,
    alreadyMember,
    alreadyInvited,
  ];
}
