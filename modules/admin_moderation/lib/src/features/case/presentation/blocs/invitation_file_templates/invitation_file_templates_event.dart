part of 'invitation_file_templates_bloc.dart';

sealed class InvitationFileTemplatesEvent extends Equatable {
  const InvitationFileTemplatesEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the invitation file reply templates unless they are loaded.
final class InvitationFileTemplatesRequestedEvent
    extends InvitationFileTemplatesEvent {
  const InvitationFileTemplatesRequestedEvent();
}
