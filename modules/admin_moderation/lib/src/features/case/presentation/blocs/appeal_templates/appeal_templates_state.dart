part of 'appeal_templates_bloc.dart';

final class AppealTemplatesState extends Equatable {
  const AppealTemplatesState({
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
