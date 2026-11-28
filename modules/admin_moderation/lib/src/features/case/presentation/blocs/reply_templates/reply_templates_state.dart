part of 'reply_templates_bloc.dart';

final class ReplyTemplatesState extends Equatable {
  const ReplyTemplatesState({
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
