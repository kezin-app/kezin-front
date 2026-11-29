part of 'invitation_file_templates_bloc.dart';

final class InvitationFileTemplatesState extends Equatable {
  const InvitationFileTemplatesState({
    this.status = const StateStatus.initial(),
    this.templates = const [],
  });

  final StateStatus status;
  final List<ReplyTemplate> templates;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, templates];
}
