part of 'join_requests_bloc.dart';

/// What the last decision did, for the message under the list.
class JoinRequestNotice extends Equatable {
  const JoinRequestNotice({required this.request, required this.decision});

  final JoinRequest request;
  final JoinRequestDecision decision;

  @override
  List<Object?> get props => [request, decision];
}

@freezed
sealed class JoinRequestsState with _$JoinRequestsState {
  const factory JoinRequestsState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<JoinRequest>[]) List<JoinRequest> requests,

    /// Requests whose decision is on its way, by participation id: true for
    /// an approval, false for a decline (the button that shows loading).
    @Default(<String, bool>{}) Map<String, bool> deciding,
    JoinRequestNotice? notice,

    /// The failure of the last decision.
    Failure? failure,
  }) = _JoinRequestsState;
}
