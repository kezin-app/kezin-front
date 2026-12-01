part of 'address_search_bloc.dart';

@freezed
sealed class AddressSearchEvent with _$AddressSearchEvent {
  const factory AddressSearchEvent.queryChanged(String query) = _QueryChanged;
}
