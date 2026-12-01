import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/search_event_addresses_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'address_search_bloc.freezed.dart';
part 'address_search_event.dart';
part 'address_search_state.dart';

/// The address search of the picker (BRQ-04 S7.5, R6): maps events to
/// states and calls one use case. A failure marks the search unavailable,
/// so the picker offers the typed address instead (A21, BRQ-14 AC9).
@injectable
class AddressSearchBloc extends Bloc<AddressSearchEvent, AddressSearchState> {
  AddressSearchBloc(this._search) : super(const AddressSearchState()) {
    on<_QueryChanged>(_onQueryChanged, transformer: restartable());
  }

  final SearchEventAddressesUseCase _search;

  static const debounce = Duration(milliseconds: 400);

  Future<void> _onQueryChanged(
    _QueryChanged event,
    Emitter<AddressSearchState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    if (event.query.trim().length <
        SearchEventAddressesUseCase.minQueryLength) {
      emit(
        state.copyWith(
          status: const StateStatus.initial(),
          results: const [],
          unavailable: false,
        ),
      );
      return;
    }
    await Future<void>.delayed(debounce);
    if (emit.isDone) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _search(event.query);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          results: const [],
          unavailable: true,
        ),
      ),
      (results) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          results: results,
          unavailable: false,
        ),
      ),
    );
  }
}
