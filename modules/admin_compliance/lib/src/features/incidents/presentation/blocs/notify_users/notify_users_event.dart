part of 'notify_users_bloc.dart';

sealed class NotifyUsersEvent extends Equatable {
  const NotifyUsersEvent();

  @override
  List<Object?> get props => const [];
}

final class NotifyUsersSubmittedEvent extends NotifyUsersEvent {
  const NotifyUsersSubmittedEvent({
    required this.incidentId,
    required this.request,
  });

  final String incidentId;
  final NotifyUsersRequest request;

  @override
  List<Object?> get props => [incidentId, request];
}

/// Forget the last result: the dialog opens clean.
final class NotifyUsersResetEvent extends NotifyUsersEvent {
  const NotifyUsersResetEvent();
}
