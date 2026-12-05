import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/load_my_events_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'my_events_list_bloc.freezed.dart';
part 'my_events_list_event.dart';
part 'my_events_list_state.dart';

/// One list of My events (BRQ-08 S1): maps the load event to states through
/// one use case. A reload keeps the list on screen while it runs.
@injectable
class MyEventsListBloc extends Bloc<MyEventsListEvent, MyEventsListState> {
  MyEventsListBloc(
    @factoryParam this.section,
    @factoryParam this.ownerId,
    this._load,
  ) : super(const MyEventsListState()) {
    on<MyEventsListLoaded>(_onLoaded, transformer: restartable());
  }

  final PlanSection section;
  final String ownerId;
  final LoadMyEventsUseCase _load;

  Future<void> _onLoaded(
    MyEventsListLoaded event,
    Emitter<MyEventsListState> emit,
  ) async {
    emit(state.copyWith(loading: true, failure: null));
    final result = await _load(LoadMyEventsParams(section, ownerId));
    result.fold(
      (failure) => emit(
        state.copyWith(loading: false, failure: failure, items: const []),
      ),
      (list) => emit(
        state.copyWith(
          loading: false,
          items: list.items,
          fromCache: list.fromCache,
        ),
      ),
    );
  }
}
