import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/get_map_config_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'map_config_event.dart';
part 'map_config_state.dart';

/// The OpenStreetMap configuration (BRQ-14 S3 step 4, R7).
@injectable
class MapConfigBloc extends Bloc<MapConfigEvent, MapConfigState> {
  MapConfigBloc(this._getMapConfigUseCase) : super(const MapConfigState()) {
    on<MapConfigStartedEvent>((event, emit) => _load(emit));
    on<MapConfigRefreshedEvent>((event, emit) => _load(emit));
  }

  final GetMapConfigUseCase _getMapConfigUseCase;

  Future<void> _load(Emitter<MapConfigState> emit) async {
    final previous = state.view;
    emit(MapConfigState(status: const StateStatus.loading(), view: previous));
    final result = await _getMapConfigUseCase(const NoParams());
    result.fold(
      (failure) => emit(
        MapConfigState(status: StateStatus.error(failure), view: previous),
      ),
      (loaded) => emit(
        MapConfigState(status: const StateStatus.success(), view: loaded),
      ),
    );
  }
}
