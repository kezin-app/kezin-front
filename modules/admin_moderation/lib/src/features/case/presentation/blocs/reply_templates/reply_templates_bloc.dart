import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'reply_templates_event.dart';
part 'reply_templates_state.dart';

@injectable
class ReplyTemplatesBloc
    extends Bloc<ReplyTemplatesEvent, ReplyTemplatesState> {
  ReplyTemplatesBloc(this._listReplyTemplatesUseCase)
    : super(const ReplyTemplatesState()) {
    on<ReplyTemplatesRequestedEvent>(_load);
  }

  final ListReplyTemplatesUseCase _listReplyTemplatesUseCase;

  Future<void> _load(
    ReplyTemplatesRequestedEvent event,
    Emitter<ReplyTemplatesState> emit,
  ) async {
    // Loaded once per case page; "Try again" asks again after a failure.
    if (state.status.isLoading || state.status is SuccessStateStatus) return;
    emit(const ReplyTemplatesState(status: StateStatus.loading()));
    final result = await _listReplyTemplatesUseCase(event.caseKind);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(ReplyTemplatesState(status: StateStatus.error(failure))),
      (templates) => emit(
        ReplyTemplatesState(
          status: const StateStatus.success(),
          templates: templates,
        ),
      ),
    );
  }
}
