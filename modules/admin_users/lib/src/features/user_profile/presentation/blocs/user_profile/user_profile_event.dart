part of 'user_profile_bloc.dart';

sealed class UserProfileEvent extends Equatable {
  const UserProfileEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened for [userId]; [caseId] is set when it was opened from
/// a case.
final class UserProfileStartedEvent extends UserProfileEvent {
  const UserProfileStartedEvent({required this.userId, this.caseId});

  final String userId;
  final String? caseId;

  @override
  List<Object?> get props => [userId, caseId];
}

/// Staff chose why they open the profile; it is read now.
final class UserProfileReasonChosenEvent extends UserProfileEvent {
  const UserProfileReasonChosenEvent(this.reason);

  final UserAccessReason reason;

  @override
  List<Object?> get props => [reason];
}

/// Read the profile again with the same reason (retry, refresh, after an
/// action). [fromButton] is true for the Refresh button: it then shows the
/// progress, not a progress line.
final class UserProfileRefreshedEvent extends UserProfileEvent {
  const UserProfileRefreshedEvent({this.fromButton = false});

  final bool fromButton;

  @override
  List<Object?> get props => [fromButton];
}
