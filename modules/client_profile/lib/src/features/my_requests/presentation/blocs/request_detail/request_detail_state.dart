part of 'request_detail_bloc.dart';

@freezed
sealed class RequestDetailState with _$RequestDetailState {
  const factory RequestDetailState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The request; null until loaded.
    RequestDetail? detail,
  }) = _RequestDetailState;
}
