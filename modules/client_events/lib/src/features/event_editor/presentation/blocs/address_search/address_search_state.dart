part of 'address_search_bloc.dart';

@freezed
sealed class AddressSearchState with _$AddressSearchState {
  const factory AddressSearchState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default('') String query,
    @Default(<AddressSuggestion>[]) List<AddressSuggestion> results,

    /// The search failed: the typed address can still be used.
    @Default(false) bool unavailable,
  }) = _AddressSearchState;
}
