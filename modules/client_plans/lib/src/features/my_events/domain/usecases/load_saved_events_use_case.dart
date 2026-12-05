import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/domain/repositories/saved_events_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the "Saved" tab of My events, newest saved first (Q-SAVE).
@lazySingleton
class LoadSavedEventsUseCase extends UseCase<List<SavedEvent>, NoParams> {
  LoadSavedEventsUseCase(this._repository);

  final SavedEventsRepository _repository;

  @override
  FutureEither<List<SavedEvent>> call(NoParams params) =>
      _repository.listSaved();
}
