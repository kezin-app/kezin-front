import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/usecases/count_feed_matches_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'filter_panel_bloc.freezed.dart';
part 'filter_panel_event.dart';
part 'filter_panel_state.dart';

/// The filter sheet (BRQ-03 S3): the draft the person edits and the live
/// number of matches for "Show N events". Maps events to states; counting is
/// one use case. A newer draft replaces the count still being asked for.
@injectable
class FilterPanelBloc extends Bloc<FilterPanelEvent, FilterPanelState> {
  FilterPanelBloc(this._count) : super(const FilterPanelState()) {
    on<_Started>(_onStarted);
    on<_Changed>(_onChanged);
    on<_CountRequested>(_onCountRequested, transformer: restartable());
  }

  /// A pause before asking, so quick taps cost one request.
  static const countDelay = Duration(milliseconds: 250);

  final CountFeedMatchesUseCase _count;

  void _onStarted(_Started event, Emitter<FilterPanelState> emit) {
    emit(FilterPanelState(draft: event.initial));
    add(const FilterPanelEvent.countRequested(delay: Duration.zero));
  }

  void _onChanged(_Changed event, Emitter<FilterPanelState> emit) {
    emit(state.copyWith(draft: event.draft, count: null));
    add(const FilterPanelEvent.countRequested(delay: countDelay));
  }

  Future<void> _onCountRequested(
    _CountRequested event,
    Emitter<FilterPanelState> emit,
  ) async {
    if (event.delay > Duration.zero) {
      await Future<void>.delayed(event.delay);
      // A newer draft replaced this request during the pause.
      if (emit.isDone) return;
    }
    final result = await _count(state.draft);
    if (emit.isDone) return;
    emit(state.copyWith(count: result.fold((_) => null, (count) => count)));
  }
}
