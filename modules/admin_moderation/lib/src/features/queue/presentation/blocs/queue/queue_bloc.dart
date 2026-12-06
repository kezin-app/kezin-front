import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/get_queue_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'queue_event.dart';
part 'queue_state.dart';

@injectable
class QueueBloc extends Bloc<QueueEvent, QueueState> {
  QueueBloc(this._getQueueUseCase, {@ignoreParam DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const QueueState()) {
    on<QueueStartedEvent>((event, emit) => _load(emit));
    on<QueueRefreshedEvent>((event, emit) => _load(emit));
    on<QueueFilterChangedEvent>(
      // Apply with nothing changed keeps the page and does not reload.
      (event, emit) => event.filter == state.filter
          ? null
          : _load(emit, filter: event.filter, page: 1),
    );
    on<QueuePageChangedEvent>((event, emit) => _load(emit, page: event.page));
  }

  final GetQueueUseCase _getQueueUseCase;
  final DateTime Function() _now;

  /// Tells the newest request from an older one still in flight, whose
  /// answer is dropped.
  int _request = 0;

  Future<void> _load(
    Emitter<QueueState> emit, {
    QueueFilter? filter,
    int? page,
  }) async {
    final id = ++_request;
    final nextFilter = filter ?? state.filter;
    final nextPage = page ?? state.page;
    final previousPage = state.page;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        filter: nextFilter,
        page: nextPage,
        // Rows of another filter never stay under the new one.
        items: filter == null ? null : const [],
        totalPages: filter == null ? null : 1,
        totalItems: filter == null ? null : 0,
      ),
    );
    final result = await _getQueueUseCase(
      GetQueueParams(filter: nextFilter, page: nextPage),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      // The rows on screen are still the previous page's.
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), page: previousPage),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          loadedAt: _now(),
          canRegister: loaded.canRegister,
        ),
      ),
    );
  }
}
