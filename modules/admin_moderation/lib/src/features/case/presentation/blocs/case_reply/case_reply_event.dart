part of 'case_reply_bloc.dart';

sealed class CaseReplyEvent extends Equatable {
  const CaseReplyEvent();

  @override
  List<Object?> get props => const [];
}

/// Send the reply in [params].
final class CaseReplySubmittedEvent extends CaseReplyEvent {
  const CaseReplySubmittedEvent(this.params);

  final ReplyToCaseParams params;

  @override
  List<Object?> get props => [params];
}
