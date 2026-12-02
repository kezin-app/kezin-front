import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/entities/share_outcome.dart';
import 'package:client_events/src/features/event_page/domain/usecases/share_event_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_share_bloc.freezed.dart';
part 'event_share_event.dart';
part 'event_share_state.dart';

/// "Share" of one event page (BRQ-07 S1): maps the tap to the use case and
/// its answer to a state. A second tap while one runs is dropped.
@injectable
class EventShareBloc extends Bloc<EventShareEvent, EventShareState> {
  EventShareBloc(@factoryParam this.eventId, this._share)
    : super(const EventShareState()) {
    on<EventSharePressed>(_onPressed, transformer: droppable());
  }

  final String eventId;
  final ShareEventUseCase _share;

  Future<void> _onPressed(
    EventSharePressed event,
    Emitter<EventShareState> emit,
  ) async {
    emit(state.copyWith(running: true));
    final result = await _share(
      ShareEventParams(
        eventId: eventId,
        title: event.title,
        isGuest: event.isGuest,
        languageCode: event.languageCode,
        categoryId: event.categoryId,
        eventType: event.eventType,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          running: false,
          failure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (outcome) => emit(switch (outcome) {
        ShareOpened() => state.copyWith(running: false),
        ShareNeedsLink() => state.copyWith(
          running: false,
          needsLink: outcome,
          needsLinkSerial: state.needsLinkSerial + 1,
        ),
      }),
    );
  }
}
