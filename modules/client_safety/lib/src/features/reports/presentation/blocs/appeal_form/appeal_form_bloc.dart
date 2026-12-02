import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/common/config/constants/client_safety_constants.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/usecases/create_appeal_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

part 'appeal_form_bloc.freezed.dart';
part 'appeal_form_event.dart';
part 'appeal_form_state.dart';

/// The appeal form (BRQ-11 S2 step 3, S4 step 2): the decision is
/// pre-filled by the contract, the text is optional context.
@injectable
class AppealFormBloc extends Bloc<AppealFormEvent, AppealFormState> {
  AppealFormBloc(@factoryParam this.contract, this._create)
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
    on<AppealFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AppealRouteContract contract;
  final CreateAppealUseCase _create;

  Future<void> _onSubmitted(
    AppealFormSubmitted event,
    Emitter<AppealFormState> emit,
  ) async {
    if (!state.descriptionValid || state.status.isLoading) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _create(
      AppealDraft(
        subject: contract.subject,
        subjectId: contract.appealCaseId,
        idempotencyKey: state.idempotencyKey,
        description: state.description,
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
