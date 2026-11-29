part of 'invitation_file_bloc.dart';

final class InvitationFileState extends Equatable {
  const InvitationFileState({
    this.status = const StateStatus.initial(),
    this.groupId,
    this.opened,
    this.loadedAt,
  });

  final StateStatus status;
  final String? groupId;

  /// The file on screen; it stays while a reload runs or fails.
  final OpenedInvitationFile? opened;

  /// When [opened] arrived: the clock the relative deadline texts count from.
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  InvitationFileState copyWith({
    StateStatus? status,
    String? groupId,
    OpenedInvitationFile? opened,
    DateTime? loadedAt,
  }) => InvitationFileState(
    status: status ?? this.status,
    groupId: groupId ?? this.groupId,
    opened: opened ?? this.opened,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [status, groupId, opened, loadedAt];
}
