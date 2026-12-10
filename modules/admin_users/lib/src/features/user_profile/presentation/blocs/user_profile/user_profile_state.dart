part of 'user_profile_bloc.dart';

final class UserProfileState extends Equatable {
  const UserProfileState({
    this.status = const StateStatus.initial(),
    this.userId = '',
    this.caseId,
    this.reason,
    this.opened,
    this.refreshing = false,
  });

  final StateStatus status;
  final String userId;

  /// The case the profile is opened from.
  final String? caseId;

  /// The chosen access reason; null until staff choose one.
  final UserAccessReason? reason;

  /// The profile on screen; it stays while a reload runs or fails.
  final OpenedUserProfile? opened;

  /// The running reload was asked for by the Refresh button.
  final bool refreshing;

  /// Whether staff must choose the access reason before anything is read.
  bool get needsReason => reason == null;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  UserProfileState copyWith({
    StateStatus? status,
    UserAccessReason? reason,
    OpenedUserProfile? opened,
    bool? refreshing,
  }) => UserProfileState(
    status: status ?? this.status,
    userId: userId,
    caseId: caseId,
    reason: reason ?? this.reason,
    opened: opened ?? this.opened,
    refreshing: refreshing ?? false,
  );

  @override
  List<Object?> get props => [
    status,
    userId,
    caseId,
    reason,
    opened,
    refreshing,
  ];
}
