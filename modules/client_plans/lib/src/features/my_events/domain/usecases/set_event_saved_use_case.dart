import 'package:client_plans/src/features/my_events/domain/repositories/saved_events_repository.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Unsaves an event from the "Saved" tab, or saves it again on "Undo"
/// (Q-SAVE).
@lazySingleton
class SetEventSavedUseCase extends UseCase<Unit, SetEventSavedParams> {
  SetEventSavedUseCase(this._repository);

  final SavedEventsRepository _repository;

  @override
  FutureEither<Unit> call(SetEventSavedParams params) =>
      _repository.setSaved(params.eventId, saved: params.saved);
}
