import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/list_app_versions_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'app_versions_event.dart';
part 'app_versions_state.dart';

/// The latest and minimum app version of every platform (BRQ-01 S9, R15).
@injectable
class AppVersionsBloc extends Bloc<AppVersionsEvent, AppVersionsState> {
  AppVersionsBloc(this._listAppVersionsUseCase)
    : super(const AppVersionsState()) {
    on<AppVersionsStartedEvent>((event, emit) => _load(emit));
    on<AppVersionsRefreshedEvent>((event, emit) => _load(emit));
  }

  final ListAppVersionsUseCase _listAppVersionsUseCase;

  Future<void> _load(Emitter<AppVersionsState> emit) async {
    final previous = state.versions;
    emit(
      AppVersionsState(status: const StateStatus.loading(), versions: previous),
    );
    final result = await _listAppVersionsUseCase(const NoParams());
    result.fold(
      (failure) => emit(
        AppVersionsState(
          status: StateStatus.error(failure),
          versions: previous,
        ),
      ),
      (loaded) => emit(
        AppVersionsState(status: const StateStatus.success(), versions: loaded),
      ),
    );
  }
}
