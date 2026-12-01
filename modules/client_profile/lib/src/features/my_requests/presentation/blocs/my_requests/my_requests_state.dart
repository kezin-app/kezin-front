part of 'my_requests_bloc.dart';

@freezed
sealed class MyRequestsState with _$MyRequestsState {
  const factory MyRequestsState({
    @Default(RequestGroupFilter.active) RequestGroupFilter group,

    /// The last loaded list of each chip; absent until it loaded once.
    @Default(<RequestGroupFilter, List<RequestItem>>{})
    Map<RequestGroupFilter, List<RequestItem>> lists,
    @Default(StateStatus.initial()) StateStatus status,
  }) = _MyRequestsState;
}
