import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_authority_notice_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'authority_notice_event.dart';
part 'authority_notice_state.dart';

/// The prefilled notice to the authorized body, read when its dialog opens
/// (BRQ-13 S5 step 2, R10).
@injectable
class AuthorityNoticeBloc
    extends Bloc<AuthorityNoticeEvent, AuthorityNoticeState> {
  AuthorityNoticeBloc(this._getAuthorityNoticeUseCase)
    : super(const AuthorityNoticeState()) {
    on<AuthorityNoticeOpenedEvent>(_onOpened);
  }

  final GetAuthorityNoticeUseCase _getAuthorityNoticeUseCase;

  Future<void> _onOpened(
    AuthorityNoticeOpenedEvent event,
    Emitter<AuthorityNoticeState> emit,
  ) async {
    emit(const AuthorityNoticeState(status: StateStatus.loading()));
    final result = await _getAuthorityNoticeUseCase(event.incidentId);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(AuthorityNoticeState(status: StateStatus.error(failure))),
      (notice) => emit(
        AuthorityNoticeState(
          status: const StateStatus.success(),
          notice: notice,
        ),
      ),
    );
  }
}
