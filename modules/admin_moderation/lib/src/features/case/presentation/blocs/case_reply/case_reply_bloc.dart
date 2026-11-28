import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_reply_event.dart';
part 'case_reply_state.dart';

@injectable
class CaseReplyBloc extends Bloc<CaseReplyEvent, CaseReplyState> {
  CaseReplyBloc(this._replyToCaseUseCase) : super(const CaseReplyState()) {
    on<CaseReplySubmittedEvent>(_send);
  }

  final ReplyToCaseUseCase _replyToCaseUseCase;

  Future<void> _send(
    CaseReplySubmittedEvent event,
    Emitter<CaseReplyState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const CaseReplyState(status: StateStatus.loading()));
    final result = await _replyToCaseUseCase(event.params);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(CaseReplyState(status: StateStatus.error(failure))),
      (detail) => emit(
        CaseReplyState(
          status: const StateStatus.success(),
          replied: detail,
          toGroup: event.params.applyToGroup,
        ),
      ),
    );
  }
}
