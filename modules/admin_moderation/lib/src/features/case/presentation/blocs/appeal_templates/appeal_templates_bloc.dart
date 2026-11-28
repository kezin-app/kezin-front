import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_appeal_templates_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'appeal_templates_event.dart';
part 'appeal_templates_state.dart';

@injectable
class AppealTemplatesBloc
    extends Bloc<AppealTemplatesEvent, AppealTemplatesState> {
  AppealTemplatesBloc(this._listAppealTemplatesUseCase)
    : super(const AppealTemplatesState()) {
    on<AppealTemplatesRequestedEvent>(_load);
  }

  final ListAppealTemplatesUseCase _listAppealTemplatesUseCase;

  Future<void> _load(
    AppealTemplatesRequestedEvent event,
    Emitter<AppealTemplatesState> emit,
  ) async {
    // Loaded once per case page; "Try again" asks again after a failure.
    if (state.status.isLoading || state.status is SuccessStateStatus) return;
    emit(const AppealTemplatesState(status: StateStatus.loading()));
    final result = await _listAppealTemplatesUseCase(const NoParams());
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(AppealTemplatesState(status: StateStatus.error(failure))),
      (templates) => emit(
        AppealTemplatesState(
          status: const StateStatus.success(),
          templates: templates,
        ),
      ),
    );
  }
}
