import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/common/config/constants/client_safety_constants.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_receipt.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/domain/usecases/list_guest_complaint_categories_use_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/submit_guest_complaint_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'guest_complaint_bloc.freezed.dart';
part 'guest_complaint_event.dart';
part 'guest_complaint_state.dart';

/// The complaint channel of a guest (BRQ-11 A1, AC3): the categories for an
/// event or the app, the e-mail for the reply and the description.
@injectable
class GuestComplaintBloc
    extends Bloc<GuestComplaintEvent, GuestComplaintState> {
  GuestComplaintBloc(
    @factoryParam this.target,
    this._categories,
    this._submit,
  ) : super(const GuestComplaintState()) {
    on<GuestComplaintStarted>(_onStarted, transformer: restartable());
    on<GuestComplaintCategoryChosen>(
      (event, emit) => emit(_edited(state.copyWith(categoryCode: event.code))),
    );
    on<GuestComplaintEmailChanged>(
      (event, emit) => emit(_edited(state.copyWith(email: event.text))),
    );
    on<GuestComplaintDescriptionChanged>(
      (event, emit) => emit(_edited(state.copyWith(description: event.text))),
    );
    on<GuestComplaintOfflineChanged>(
      (event, emit) => emit(
        _edited(
          state.copyWith(
            offline: event.value,
            offlineDate: event.value ? state.offlineDate : null,
          ),
        ),
      ),
    );
    on<GuestComplaintOfflineDateChanged>(
      (event, emit) => emit(_edited(state.copyWith(offlineDate: event.date))),
    );
    on<GuestComplaintSubmitted>(_onSubmitted, transformer: droppable());
  }

  static final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Only an event and the app itself can be reported by a guest.
  final ReportTarget target;
  final ListGuestComplaintCategoriesUseCase _categories;
  final SubmitGuestComplaintUseCase _submit;

  GuestComplaintState _edited(GuestComplaintState next) =>
      next.copyWith(submitStatus: const StateStatus.initial());

  String? get _eventId =>
      target.kind == ReportTargetKind.event ? target.targetId : null;

  Future<void> _onStarted(
    GuestComplaintStarted event,
    Emitter<GuestComplaintState> emit,
  ) async {
    // A retry keeps the error on screen; its Retry button shows the load.
    emit(
      state.loadStatus.isError
          ? state.copyWith(retrying: true)
          : state.copyWith(loadStatus: const StateStatus.loading()),
    );
    final result = await _categories(
      _eventId == null ? ReportTargetKind.platform : ReportTargetKind.event,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(loadStatus: StateStatus.error(failure), retrying: false),
      ),
      (categories) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          retrying: false,
          categories: categories,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(
    GuestComplaintSubmitted event,
    Emitter<GuestComplaintState> emit,
  ) async {
    final code = state.categoryCode;
    if (!state.canSubmit || code == null) return;
    emit(state.copyWith(submitStatus: const StateStatus.loading()));
    final result = await _submit(
      GuestComplaintDraft(
        email: state.email.trim(),
        eventId: _eventId,
        categoryCode: code,
        description: state.description.trim(),
        happenedOffline: state.offline,
        offlineDate: state.offlineDate,
      ),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(submitStatus: StateStatus.error(failure))),
      (receipt) => emit(
        state.copyWith(
          submitStatus: const StateStatus.success(),
          receipt: receipt,
        ),
      ),
    );
  }
}
