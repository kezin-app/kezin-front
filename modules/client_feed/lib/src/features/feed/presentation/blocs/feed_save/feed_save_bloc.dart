import 'package:client_feed/src/features/feed/domain/usecases/set_feed_event_saved_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'feed_save_bloc.freezed.dart';
part 'feed_save_event.dart';
part 'feed_save_state.dart';

/// The Save toggles of the feed and search cards (BRQ-03 S1.4, A5; Q-SAVE).
/// A toggle flips at once; a failure reverts it and is reported once. A tap
/// on a card whose save runs is dropped. Guests never reach it: their tap
/// opens the auth wall with the pending `save` action.
@injectable
class FeedSaveBloc extends Bloc<FeedSaveEvent, FeedSaveState> {
  FeedSaveBloc(this._setSaved) : super(const FeedSaveState()) {
    on<FeedSaveToggled>(_onToggled);
    on<FeedSaveReset>((event, emit) => emit(const FeedSaveState()));
  }

  final SetFeedEventSavedUseCase _setSaved;

  Future<void> _onToggled(
    FeedSaveToggled event,
    Emitter<FeedSaveState> emit,
  ) async {
    final id = event.eventId;
    if (state.busy.contains(id)) return;
    final previous = state.saved[id];
    emit(
      state.copyWith(
        saved: {...state.saved, id: event.saved},
        busy: {...state.busy, id},
      ),
    );
    final result = await _setSaved(
      SetFeedEventSavedParams(id, saved: event.saved),
    );
    final busy = {...state.busy}..remove(id);
    result.fold(
      (_) {
        final saved = {...state.saved}..remove(id);
        if (previous != null) saved[id] = previous;
        emit(
          state.copyWith(
            saved: saved,
            busy: busy,
            failedToSave: event.saved,
            failureSerial: state.failureSerial + 1,
          ),
        );
      },
      (isSaved) => emit(
        state.copyWith(saved: {...state.saved, id: isSaved}, busy: busy),
      ),
    );
  }
}
