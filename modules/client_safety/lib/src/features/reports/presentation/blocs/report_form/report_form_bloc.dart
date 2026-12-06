import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/domain/entities/submit_report_outcome.dart';
import 'package:client_safety/src/features/reports/domain/usecases/list_report_categories_use_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/pick_evidence_use_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/submit_report_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

part 'report_form_bloc.freezed.dart';
part 'report_form_event.dart';
part 'report_form_state.dart';

/// The report form (BRQ-11 S1): the categories of the target, the fields and
/// the submission. Maps events to states; each event calls one use case.
@injectable
class ReportFormBloc extends Bloc<ReportFormEvent, ReportFormState> {
  ReportFormBloc(
    @factoryParam this.target,
    this._categories,
    this._pickEvidence,
    this._submit,
  ) : super(ReportFormState(idempotencyKey: const Uuid().v4())) {
    on<ReportFormStarted>(_onStarted, transformer: restartable());
    on<ReportFormCategoryChosen>(
      (event, emit) => emit(_changed(state.copyWith(categoryCode: event.code))),
    );
    on<ReportFormDescriptionChanged>(
      (event, emit) => emit(_changed(state.copyWith(description: event.text))),
    );
    on<ReportFormOfflineChanged>(
      (event, emit) => emit(
        _changed(
          state.copyWith(
            offline: event.value,
            offlineDate: event.value ? state.offlineDate : null,
          ),
        ),
      ),
    );
    on<ReportFormOfflineDateChanged>(
      (event, emit) => emit(_changed(state.copyWith(offlineDate: event.date))),
    );
    on<ReportFormContactChanged>(
      (event, emit) =>
          emit(_changed(state.copyWith(contactAllowed: event.value))),
    );
    on<ReportFormBlockChanged>(
      (event, emit) => emit(_changed(state.copyWith(alsoBlock: event.value))),
    );
    on<ReportFormDepictedChanged>(
      (event, emit) => emit(_changed(state.copyWith(depicted: event.value))),
    );
    on<ReportFormScreenshotsRequested>(
      _onScreenshots,
      transformer: droppable(),
    );
    on<ReportFormScreenshotRemoved>(
      (event, emit) => emit(
        _changed(
          state.copyWith(
            files: [
              for (var i = 0; i < state.files.length; i++)
                if (i != event.index) state.files[i],
            ],
          ),
        ),
      ),
    );
    on<ReportFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  static const minLength = 20;
  static const maxLength = 1000;
  static const maxScreenshots = 3;

  final ReportTarget target;
  final ListReportCategoriesUseCase _categories;
  final PickEvidenceUseCase _pickEvidence;
  final SubmitReportUseCase _submit;

  /// A change of the content is a new action: it gets its own key, so a
  /// retry of the unchanged report repeats the key and an edited one does
  /// not meet `IDEMPOTENCY_KEY_REUSED`.
  ReportFormState _changed(ReportFormState next) => next.copyWith(
    idempotencyKey: const Uuid().v4(),
    submitStatus: const StateStatus.initial(),
  );

  Future<void> _onStarted(
    ReportFormStarted event,
    Emitter<ReportFormState> emit,
  ) async {
    // A retry keeps the error on screen; its Retry button shows the load.
    emit(
      state.loadStatus.isError
          ? state.copyWith(retrying: true)
          : state.copyWith(loadStatus: const StateStatus.loading()),
    );
    final result = await _categories(target.kind);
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

  Future<void> _onScreenshots(
    ReportFormScreenshotsRequested event,
    Emitter<ReportFormState> emit,
  ) async {
    final room = maxScreenshots - state.files.length;
    if (room <= 0) return;
    final result = await _pickEvidence(room);
    result.fold((_) {}, (picked) {
      if (picked.isEmpty) return;
      emit(
        _changed(
          state.copyWith(files: [...state.files, ...picked.take(room)]),
        ),
      );
    });
  }

  Future<void> _onSubmitted(
    ReportFormSubmitted event,
    Emitter<ReportFormState> emit,
  ) async {
    final category = state.category;
    if (!state.canSubmit || category == null) return;
    emit(state.copyWith(submitStatus: const StateStatus.loading()));
    final result = await _submit(
      ReportDraft(
        kind: target.kind,
        targetId: target.targetId,
        categoryCode: category.code,
        description: state.description.trim(),
        idempotencyKey: state.idempotencyKey,
        evidence: state.files,
        happenedOffline: state.offline,
        offlineDate: state.offlineDate,
        contactAllowed: state.contactAllowed,
        alsoBlockUserId: state.alsoBlock ? target.authorId : null,
        isDepictedPerson: state.asksDepicted(target.kind) && state.depicted,
      ),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(submitStatus: StateStatus.error(failure))),
      (outcome) => emit(
        state.copyWith(
          submitStatus: const StateStatus.success(),
          outcome: outcome,
        ),
      ),
    );
  }
}
