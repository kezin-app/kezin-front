import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'user_profile_event.dart';
part 'user_profile_state.dart';

@injectable
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc(this._getUserProfileUseCase)
    : super(const UserProfileState()) {
    on<UserProfileStartedEvent>(_started);
    on<UserProfileReasonChosenEvent>(
      (event, emit) => _load(emit, reason: event.reason),
    );
    on<UserProfileRefreshedEvent>(
      (event, emit) =>
          _load(emit, reason: state.reason, refreshing: event.fromButton),
    );
  }

  final GetUserProfileUseCase _getUserProfileUseCase;

  Future<void> _started(
    UserProfileStartedEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    final caseId = event.caseId?.trim();
    final fromCase = caseId != null && caseId.isNotEmpty;
    emit(
      UserProfileState(
        userId: event.userId,
        caseId: fromCase ? caseId : null,
        reason: fromCase ? UserAccessReason.caseReview : null,
      ),
    );
    // From a case the reason is case review and nobody is asked; otherwise
    // the profile is not read before the reason is chosen (BRQ-13 R7).
    if (fromCase) await _load(emit, reason: UserAccessReason.caseReview);
  }

  Future<void> _load(
    Emitter<UserProfileState> emit, {
    required UserAccessReason? reason,
    bool refreshing = false,
  }) async {
    if (reason == null || state.status.isLoading) return;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        reason: reason,
        refreshing: refreshing,
      ),
    );
    final result = await _getUserProfileUseCase(
      UserProfileRequest(
        userId: state.userId,
        accessReason: reason,
        caseId: state.caseId,
      ),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (opened) => emit(
        state.copyWith(status: const StateStatus.success(), opened: opened),
      ),
    );
  }
}
