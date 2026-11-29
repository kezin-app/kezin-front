import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_invitation_file_templates_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'invitation_file_templates_event.dart';
part 'invitation_file_templates_state.dart';

@injectable
class InvitationFileTemplatesBloc
    extends Bloc<InvitationFileTemplatesEvent, InvitationFileTemplatesState> {
  InvitationFileTemplatesBloc(this._listInvitationFileTemplatesUseCase)
    : super(const InvitationFileTemplatesState()) {
    on<InvitationFileTemplatesRequestedEvent>(_load);
  }

  final ListInvitationFileTemplatesUseCase _listInvitationFileTemplatesUseCase;

  Future<void> _load(
    InvitationFileTemplatesRequestedEvent event,
    Emitter<InvitationFileTemplatesState> emit,
  ) async {
    // Loaded once per file page; "Try again" asks again after a failure.
    if (state.status.isLoading || state.status is SuccessStateStatus) return;
    emit(const InvitationFileTemplatesState(status: StateStatus.loading()));
    final result = await _listInvitationFileTemplatesUseCase(const NoParams());
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        InvitationFileTemplatesState(status: StateStatus.error(failure)),
      ),
      (templates) => emit(
        InvitationFileTemplatesState(
          status: const StateStatus.success(),
          templates: templates,
        ),
      ),
    );
  }
}
