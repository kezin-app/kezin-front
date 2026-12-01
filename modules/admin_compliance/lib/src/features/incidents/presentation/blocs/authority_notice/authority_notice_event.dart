part of 'authority_notice_bloc.dart';

sealed class AuthorityNoticeEvent extends Equatable {
  const AuthorityNoticeEvent();

  @override
  List<Object?> get props => const [];
}

final class AuthorityNoticeOpenedEvent extends AuthorityNoticeEvent {
  const AuthorityNoticeOpenedEvent(this.incidentId);

  final String incidentId;

  @override
  List<Object?> get props => [incidentId];
}
