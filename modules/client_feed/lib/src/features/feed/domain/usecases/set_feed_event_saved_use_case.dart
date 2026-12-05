import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class SetFeedEventSavedParams extends Equatable {
  const SetFeedEventSavedParams(this.eventId, {required this.saved});

  final String eventId;

  /// True saves the event, false removes it from the saved ones.
  final bool saved;

  @override
  List<Object?> get props => [eventId, saved];
}

/// The Save toggle of a feed card (BRQ-03 S1.4, A5; Q-SAVE): saves the event
/// through the events module, which owns saving and tracks failures. Returns
/// the state the server holds.
@lazySingleton
class SetFeedEventSavedUseCase extends UseCase<bool, SetFeedEventSavedParams> {
  SetFeedEventSavedUseCase(this._saver);

  final EventSaver _saver;

  @override
  FutureEither<bool> call(SetFeedEventSavedParams params) =>
      _saver.setSaved(params.eventId, saved: params.saved);
}
