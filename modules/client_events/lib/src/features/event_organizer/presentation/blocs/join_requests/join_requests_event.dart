part of 'join_requests_bloc.dart';

@freezed
sealed class JoinRequestsEvent with _$JoinRequestsEvent {
  const factory JoinRequestsEvent.started() = _Started;

  /// Approve or decline [request].
  const factory JoinRequestsEvent.decided({
    required JoinRequest request,
    required bool approve,
  }) = _Decided;
}
