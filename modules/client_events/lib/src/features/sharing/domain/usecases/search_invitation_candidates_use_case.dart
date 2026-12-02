import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/search_candidates_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Finds Kezin users to invite by display name only (BRQ-07 S4 step 1, R8,
/// AC16). A blank query asks nothing: the server has no list of everybody.
@lazySingleton
class SearchInvitationCandidatesUseCase
    extends UseCase<List<InvitationCandidate>, SearchCandidatesParams> {
  SearchInvitationCandidatesUseCase(this._repository);

  final InvitationRepository _repository;

  @override
  FutureEither<List<InvitationCandidate>> call(SearchCandidatesParams params) {
    final query = params.query.trim();
    if (query.isEmpty) {
      return Future.value(const Right(<InvitationCandidate>[]));
    }
    return _repository.searchCandidates(params.eventId, query);
  }
}
