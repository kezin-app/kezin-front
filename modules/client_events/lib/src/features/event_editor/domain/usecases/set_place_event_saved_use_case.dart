import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class SetPlaceEventSavedParams extends Equatable {
  const SetPlaceEventSavedParams(this.eventId, {required this.saved});

  final String eventId;

  /// True saves the event, false removes it from the saved ones.
  final bool saved;

  @override
  List<Object?> get props => [eventId, saved];
}

/// The Save toggle of an event card on the place page (BRQ-03 S1.4).
/// Returns the state the server holds.
@lazySingleton
class SetPlaceEventSavedUseCase
    extends UseCase<bool, SetPlaceEventSavedParams> {
  SetPlaceEventSavedUseCase(this._saver);

  final EventSaver _saver;

  @override
  FutureEither<bool> call(SetPlaceEventSavedParams params) =>
      _saver.setSaved(params.eventId, saved: params.saved);
}
