import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/features/sharing/domain/usecases/get_invitation_quota_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/search_candidates_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/search_invitation_candidates_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/send_invitations_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/send_invitations_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'invite_users_bloc.freezed.dart';
part 'invite_users_event.dart';
part 'invite_users_state.dart';

/// "Invite" of one event (BRQ-07 S4): the quota, the search by display name,
/// the ticked people and the send. Maps events to states and calls one use
/// case per event.
@injectable
class InviteUsersBloc extends Bloc<InviteUsersEvent, InviteUsersState> {
  InviteUsersBloc(
    @factoryParam this.eventId,
    this._quota,
    this._search,
    this._send,
  ) : super(const InviteUsersState()) {
    on<InviteUsersStarted>(_onStarted, transformer: restartable());
    // A newer query replaces the older one that still waits or runs.
    on<InviteUsersQueryChanged>(_onQueryChanged, transformer: restartable());
    on<InviteUsersToggled>(_onToggled);
    on<InviteUsersSendPressed>(_onSend, transformer: droppable());
  }

  /// The pause after typing before the search runs.
  static const searchDelay = Duration(milliseconds: 300);

  final String eventId;
  final GetInvitationQuotaUseCase _quota;
  final SearchInvitationCandidatesUseCase _search;
  final SendInvitationsUseCase _send;

  Future<void> _onStarted(
    InviteUsersStarted event,
    Emitter<InviteUsersState> emit,
  ) async {
    emit(state.copyWith(quotaFailure: null));
    final result = await _quota(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(quotaFailure: failure)),
      (quota) => emit(state.copyWith(quota: quota)),
    );
  }

  Future<void> _onQueryChanged(
    InviteUsersQueryChanged event,
    Emitter<InviteUsersState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    // Typing waits for a pause before the search runs.
    await Future<void>.delayed(searchDelay);
    // A newer query replaced this one during the pause.
    if (emit.isDone) return;
    emit(state.copyWith(searching: true));
    final result = await _search(SearchCandidatesParams(eventId, event.query));
    result.fold(
      (failure) => emit(
        state.copyWith(searching: false, searchFailure: failure),
      ),
      (candidates) => emit(
        state.copyWith(
          searching: false,
          searchFailure: null,
          candidates: candidates,
        ),
      ),
    );
  }

  void _onToggled(InviteUsersToggled event, Emitter<InviteUsersState> emit) {
    final selected = [...state.selected];
    if (selected.remove(event.userId)) {
      emit(state.copyWith(selected: selected));
      return;
    }
    final remaining = state.quota?.remainingToday ?? 0;
    // The 31st of the day is not offered; the limit is shown (R5, A5, AC7).
    if (selected.length >= remaining) {
      emit(state.copyWith(limitSerial: state.limitSerial + 1));
      return;
    }
    emit(state.copyWith(selected: [...selected, event.userId]));
  }

  Future<void> _onSend(
    InviteUsersSendPressed event,
    Emitter<InviteUsersState> emit,
  ) async {
    if (state.selected.isEmpty) return;
    emit(state.copyWith(sending: true));
    final sentTo = state.selected;
    final result = await _send(SendInvitationsParams(eventId, sentTo));
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            sending: false,
            failure: failure,
            failureSerial: state.failureSerial + 1,
          ),
        );
        // A refusal by the limit or the cooldown changes what the screen
        // offers: read the quota again.
        if (failure is InvitationFailure &&
            (failure.reason == InvitationFailureReason.cooldownActive ||
                failure.reason == InvitationFailureReason.dailyLimitReached)) {
          add(const InviteUsersEvent.started());
        }
      },
      (sent) {
        final quota = state.quota;
        emit(
          state.copyWith(
            sending: false,
            selected: const [],
            sentSerial: state.sentSerial + 1,
            quota: quota == null
                ? null
                : InvitationQuota(
                    dailyLimit: quota.dailyLimit,
                    remainingToday: sent.remainingToday,
                    resetsAt: sent.resetsAt,
                    cooldown: quota.cooldown,
                  ),
            // The invited people stay in the list, marked as invited.
            candidates: [
              for (final c in state.candidates)
                if (sentTo.contains(c.userId))
                  InvitationCandidate(
                    userId: c.userId,
                    displayName: c.displayName,
                    avatarUrl: c.avatarUrl,
                    alreadyMember: c.alreadyMember,
                    alreadyInvited: true,
                  )
                else
                  c,
            ],
          ),
        );
      },
    );
  }
}
