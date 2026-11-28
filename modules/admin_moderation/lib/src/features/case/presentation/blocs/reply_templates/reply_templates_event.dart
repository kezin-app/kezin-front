part of 'reply_templates_bloc.dart';

sealed class ReplyTemplatesEvent extends Equatable {
  const ReplyTemplatesEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the templates unless they are loaded.
final class ReplyTemplatesRequestedEvent extends ReplyTemplatesEvent {
  const ReplyTemplatesRequestedEvent();
}
