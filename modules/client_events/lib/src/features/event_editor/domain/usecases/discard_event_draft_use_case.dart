import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "New event": forgets the kept Draft (BRQ-04 S1.1, AC22). A failure to
/// clear is not shown; the next edit overwrites the old Draft anyway.
@lazySingleton
class DiscardEventDraftUseCase extends UseCase<Unit, String> {
  DiscardEventDraftUseCase(this._repository);

  final EventDraftRepository _repository;

  @override
  FutureEither<Unit> call(String ownerId) async {
    try {
      await _repository.clear(ownerId);
    } on Object {
      // Ignored, see above.
    }
    return const Right(unit);
  }
}
