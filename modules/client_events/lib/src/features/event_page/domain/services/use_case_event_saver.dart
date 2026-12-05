import 'package:client_events/src/features/event_page/domain/usecases/set_event_saved_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Save for other modules (the feed card): the same save as the event page,
/// tracked the same way.
@LazySingleton(as: EventSaver)
class UseCaseEventSaver implements EventSaver {
  UseCaseEventSaver(this._setSaved);

  final SetEventSavedUseCase _setSaved;

  @override
  FutureEither<bool> setSaved(String eventId, {required bool saved}) =>
      _setSaved(SetEventSavedParams(eventId, saved: saved));
}
