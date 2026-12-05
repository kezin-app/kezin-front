import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/usecases/list_near_you_districts_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'district_picker_bloc.freezed.dart';
part 'district_picker_event.dart';
part 'district_picker_state.dart';

/// The districts the person can choose when location is not available
/// (BRQ-03 S6 step 2, AC11). Maps the event to states; a repeated start
/// (Retry) restarts the load.
@injectable
class DistrictPickerBloc
    extends Bloc<DistrictPickerEvent, DistrictPickerState> {
  DistrictPickerBloc(this._list) : super(const DistrictPickerState()) {
    on<_Started>(_onStarted, transformer: restartable());
  }

  final ListNearYouDistrictsUseCase _list;

  Future<void> _onStarted(
    _Started event,
    Emitter<DistrictPickerState> emit,
  ) async {
    emit(
      state.status.isError
          ? state.copyWith(isRetrying: true)
          : state.copyWith(status: const StateStatus.loading()),
    );
    final result = await _list(
      ListNearYouDistrictsParams(
        cityId: event.cityId,
        languageCode: event.languageCode,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), isRetrying: false),
      ),
      (districts) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          isRetrying: false,
          districts: districts,
        ),
      ),
    );
  }
}
