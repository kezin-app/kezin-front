part of 'case_reply_bloc.dart';

final class CaseReplyState extends Equatable {
  const CaseReplyState({
    this.status = const StateStatus.initial(),
    this.replied,
    this.toGroup = false,
  });

  final StateStatus status;

  /// The case as the server returned it after the last reply.
  final CaseDetail? replied;

  /// Whether the last reply went to every reporter of the group.
  final bool toGroup;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, replied, toGroup];
}
