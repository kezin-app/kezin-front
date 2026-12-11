import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/usecases/load_feed_mode_use_case.dart';
import 'package:client_feed/src/common/feed_mode/domain/usecases/set_feed_mode_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'feed_mode_bloc.freezed.dart';
part 'feed_mode_event.dart';
part 'feed_mode_state.dart';

/// The non-personalized switch of the feed (BRQ-03 S2): maps events to
/// states; reading the stored mode and saving a change are one use case
/// each. A change shows at once and is taken back with a failure when the
/// save fails; a toggle while a save runs is dropped.
@injectable
class FeedModeBloc extends Bloc<FeedModeEvent, FeedModeState> {
  FeedModeBloc(this._load, this._set) : super(const FeedModeState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Toggled>(_onToggled, transformer: droppable());
  }

  final LoadFeedModeUseCase _load;
  final SetFeedModeUseCase _set;

  Future<void> _onStarted(_Started event, Emitter<FeedModeState> emit) async {
    final result = await _load(const NoParams());
    // A toggle made meanwhile is newer than what was read.
    if (state.saving) return;
    // A failed read keeps the mode shown, at first the default; the server
    // still orders the feed by the stored mode and the next toggle saves an
    // explicit value.
    emit(state.copyWith(mode: result.getOrElse(() => state.mode)));
  }

  Future<void> _onToggled(_Toggled event, Emitter<FeedModeState> emit) async {
    final previous = state.mode;
    final next = event.nonPersonalized
        ? FeedMode.nonPersonalized
        : FeedMode.personalized;
    if (next == previous) return;
    emit(state.copyWith(mode: next, saving: true, failure: null));
    final result = await _set(next);
    result.fold(
      (failure) => emit(
        state.copyWith(
          mode: previous,
          saving: false,
          failure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(saving: false, appliedSerial: state.appliedSerial + 1),
      ),
    );
  }
}
