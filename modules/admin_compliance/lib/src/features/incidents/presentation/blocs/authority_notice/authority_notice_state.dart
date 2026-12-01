part of 'authority_notice_bloc.dart';

final class AuthorityNoticeState extends Equatable {
  const AuthorityNoticeState({
    this.status = const StateStatus.initial(),
    this.notice,
  });

  final StateStatus status;
  final AuthorityNotice? notice;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, notice];
}
