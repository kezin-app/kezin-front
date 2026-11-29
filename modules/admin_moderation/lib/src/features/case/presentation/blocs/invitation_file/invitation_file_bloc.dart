import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_invitation_file_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'invitation_file_event.dart';
part 'invitation_file_state.dart';

/// The invitation file on screen (BRQ-13 S9 step 2).
@injectable
class InvitationFileBloc
    extends Bloc<InvitationFileEvent, InvitationFileState> {
  InvitationFileBloc(
    this._getInvitationFileUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const InvitationFileState()) {
    on<InvitationFileStartedEvent>((event, emit) => _load(emit, event.groupId));
    on<InvitationFileRefreshedEvent>((event, emit) async {
      final groupId = state.groupId;
      if (groupId != null) await _load(emit, groupId);
    });
    on<InvitationFileReplacedEvent>(
      (event, emit) => emit(
        state.copyWith(opened: state.opened?.withFile(event.file)),
      ),
    );
  }

  final GetInvitationFileUseCase _getInvitationFileUseCase;
  final DateTime Function() _now;

  Future<void> _load(
    Emitter<InvitationFileState> emit,
    String groupId,
  ) async {
    emit(
      state.copyWith(status: const StateStatus.loading(), groupId: groupId),
    );
    final result = await _getInvitationFileUseCase(
      GetInvitationFileParams(groupId),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (opened) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          opened: opened,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
