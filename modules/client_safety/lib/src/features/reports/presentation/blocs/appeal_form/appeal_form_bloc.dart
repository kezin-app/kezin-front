import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/common/config/constants/client_safety_constants.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_target.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/usecases/create_appeal_use_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/pick_evidence_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

part 'appeal_form_bloc.freezed.dart';
part 'appeal_form_event.dart';
part 'appeal_form_state.dart';

/// The appeal form (BRQ-11 S2 step 3, S4 step 2): the decision is
/// pre-filled by the path, the text is optional context.
@injectable
class AppealFormBloc extends Bloc<AppealFormEvent, AppealFormState> {
  AppealFormBloc(@factoryParam this.target, this._create, this._pickEvidence)
    : super(AppealFormState(idempotencyKey: const Uuid().v4())) {
    on<AppealFormDescriptionChanged>(
      (event, emit) => emit(
        state.copyWith(
          description: event.text,
          idempotencyKey: const Uuid().v4(),
          status: const StateStatus.initial(),
        ),
      ),
    );
    on<AppealFormScreenshotsRequested>(
      _onScreenshots,
      transformer: droppable(),
    );
    on<AppealFormScreenshotRemoved>(
      (event, emit) => emit(
        state.copyWith(
          files: [...state.files]..removeAt(event.index),
          idempotencyKey: const Uuid().v4(),
        ),
      ),
    );
    on<AppealFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AppealTarget target;
  final CreateAppealUseCase _create;
  final PickEvidenceUseCase _pickEvidence;

  /// An appeal takes up to 3 screenshots (`evidence_media_ids`).
  static const maxScreenshots = 3;

  Future<void> _onScreenshots(
    AppealFormScreenshotsRequested event,
    Emitter<AppealFormState> emit,
  ) async {
    final room = maxScreenshots - state.files.length;
    if (room <= 0 || state.status.isLoading) return;
    final result = await _pickEvidence(room);
    result.fold((_) {}, (picked) {
      if (picked.isEmpty) return;
      emit(
        state.copyWith(
          files: [...state.files, ...picked.take(room)],
          idempotencyKey: const Uuid().v4(),
        ),
      );
    });
  }

  Future<void> _onSubmitted(
    AppealFormSubmitted event,
    Emitter<AppealFormState> emit,
  ) async {
    if (!state.descriptionValid || state.status.isLoading) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _create(
      AppealDraft(
        subject: target.subject,
        subjectId: target.appealCaseId,
        idempotencyKey: state.idempotencyKey,
        description: state.description,
        evidence: state.files,
      ),
    );
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (receipt) => emit(
        state.copyWith(status: const StateStatus.success(), receipt: receipt),
      ),
    );
  }
}
