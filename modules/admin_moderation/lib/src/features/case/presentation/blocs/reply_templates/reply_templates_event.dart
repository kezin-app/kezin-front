part of 'reply_templates_bloc.dart';

sealed class ReplyTemplatesEvent extends Equatable {
  const ReplyTemplatesEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the templates for a case of [caseKind] unless they are loaded.
final class ReplyTemplatesRequestedEvent extends ReplyTemplatesEvent {
  const ReplyTemplatesRequestedEvent(this.caseKind);

  final ReportCaseKind caseKind;

  @override
  List<Object?> get props => [caseKind];
}
