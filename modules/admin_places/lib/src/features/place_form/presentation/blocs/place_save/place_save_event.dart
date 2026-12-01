part of 'place_save_bloc.dart';

sealed class PlaceSaveEvent extends Equatable {
  const PlaceSaveEvent();

  @override
  List<Object?> get props => const [];
}

final class PlaceSaveSubmittedEvent extends PlaceSaveEvent {
  const PlaceSaveSubmittedEvent(this.params);

  final SavePlaceParams params;

  @override
  List<Object?> get props => [params];
}

/// Forget the last result (the user edits again).
final class PlaceSaveResetEvent extends PlaceSaveEvent {
  const PlaceSaveResetEvent();
}
