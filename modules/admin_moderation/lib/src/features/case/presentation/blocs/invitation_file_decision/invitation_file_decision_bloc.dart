import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_invitation_file_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'invitation_file_decision_event.dart';
part 'invitation_file_decision_state.dart';

@injectable
class InvitationFileDecisionBloc
    extends Bloc<InvitationFileDecisionEvent, InvitationFileDecisionState> {
  InvitationFileDecisionBloc(this._resolveInvitationFileUseCase)
    : super(const InvitationFileDecisionState()) {
    on<InvitationFileDecisionSubmittedEvent>(_resolve);
    on<InvitationFileDecisionResetEvent>(
      (event, emit) => emit(const InvitationFileDecisionState()),
    );
  }

  final ResolveInvitationFileUseCase _resolveInvitationFileUseCase;

  Future<void> _resolve(
    InvitationFileDecisionSubmittedEvent event,
    Emitter<InvitationFileDecisionState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const InvitationFileDecisionState(status: StateStatus.loading()));
    final result = await _resolveInvitationFileUseCase(event.params);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        InvitationFileDecisionState(status: StateStatus.error(failure)),
      ),
      (file) => emit(
        InvitationFileDecisionState(
          status: const StateStatus.success(),
          decided: file,
        ),
      ),
    );
  }
}
