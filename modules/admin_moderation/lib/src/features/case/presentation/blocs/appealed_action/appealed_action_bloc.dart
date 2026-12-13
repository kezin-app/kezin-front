import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_appealed_action_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'appealed_action_event.dart';
part 'appealed_action_state.dart';

@injectable
class AppealedActionBloc
    extends Bloc<AppealedActionEvent, AppealedActionState> {
  AppealedActionBloc(this._getAppealedActionUseCase)
    : super(const AppealedActionState()) {
    on<AppealedActionRequestedEvent>(_load);
  }

  final GetAppealedActionUseCase _getAppealedActionUseCase;

  Future<void> _load(
    AppealedActionRequestedEvent event,
    Emitter<AppealedActionState> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(const AppealedActionState(status: StateStatus.loading()));
    final result = await _getAppealedActionUseCase(
      GetAppealedActionParams(event.actionId),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(AppealedActionState(status: StateStatus.error(failure))),
      (action) => emit(
        AppealedActionState(
          status: const StateStatus.success(),
          action: action,
        ),
      ),
    );
  }
}
