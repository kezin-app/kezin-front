import 'package:equatable/equatable.dart';

class SetEventSavedParams extends Equatable {
  const SetEventSavedParams(this.eventId, {required this.saved});

  final String eventId;
  final bool saved;

  @override
  List<Object?> get props => [eventId, saved];
}
