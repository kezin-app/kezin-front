import 'package:client_events/src/features/event_organizer/domain/entities/join_request.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/join_request_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The pending requests of an own Approval event (BRQ-05 S2 step 2). After
/// the start or a cancellation the server lists none (A7).
@lazySingleton
class ListJoinRequestsUseCase extends UseCase<List<JoinRequest>, String> {
  ListJoinRequestsUseCase(this._repository);

  final JoinRequestRepository _repository;

  @override
  FutureEither<List<JoinRequest>> call(String eventId) =>
      _repository.list(eventId);
}
