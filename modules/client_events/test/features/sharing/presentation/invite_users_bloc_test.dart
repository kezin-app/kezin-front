import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/get_invitation_quota_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/search_invitation_candidates_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/send_invitations_use_case.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/invite_users/invite_users_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockInvitationRepository extends Mock implements InvitationRepository {}

class _MockGetInvitationQuotaUseCase extends Mock
    implements GetInvitationQuotaUseCase {}

class _MockSendInvitationsUseCase extends Mock
    implements SendInvitationsUseCase {}

const _candidate = InvitationCandidate(
  userId: 'u-1',
  displayName: 'Aliya',
  alreadyMember: false,
  alreadyInvited: false,
);

/// The search of the invite screen (BRQ-07 S4 step 1).
void main() {
  test('typing without a pause searches once, for the last query', () async {
    final repository = _MockInvitationRepository();
    when(
      () => repository.searchCandidates(any(), any()),
    ).thenAnswer((_) async => const Right([_candidate]));
    final bloc = InviteUsersBloc(
      'e-1',
      _MockGetInvitationQuotaUseCase(),
      SearchInvitationCandidatesUseCase(repository),
      _MockSendInvitationsUseCase(),
    );
    addTearDown(bloc.close);

    final found = bloc.stream.firstWhere((s) => s.candidates.isNotEmpty);
    for (final query in ['A', 'Al', 'Ali', 'Aliy', 'Aliya']) {
      bloc.add(InviteUsersEvent.queryChanged(query));
    }
    await found;

    verify(() => repository.searchCandidates('e-1', 'Aliya')).called(1);
    verifyNoMoreInteractions(repository);
    expect(bloc.state.candidates, [_candidate]);
    expect(bloc.state.searching, isFalse);
  });
}
