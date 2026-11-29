part of 'invitation_file_bloc.dart';

sealed class InvitationFileEvent extends Equatable {
  const InvitationFileEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened the file of [groupId]: load it.
final class InvitationFileStartedEvent extends InvitationFileEvent {
  const InvitationFileStartedEvent(this.groupId);

  final String groupId;

  @override
  List<Object?> get props => [groupId];
}

/// Reload the file (the retry and refresh buttons).
final class InvitationFileRefreshedEvent extends InvitationFileEvent {
  const InvitationFileRefreshedEvent();
}

/// The server decided the file: show [file].
final class InvitationFileReplacedEvent extends InvitationFileEvent {
  const InvitationFileReplacedEvent(this.file);

  final InvitationFile file;

  @override
  List<Object?> get props => [file];
}
