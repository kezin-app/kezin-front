import 'package:equatable/equatable.dart';

/// The answer to a cancellation (BRQ-04 S3, A6, A10).
class EventCancelResult extends Equatable {
  const EventCancelResult({required this.countedInReputation});

  /// False when nobody joined or nobody besides the Organizer confirmed
  /// (A6, A10): the cancellation is not counted in reputation (AC8).
  final bool countedInReputation;

  @override
  List<Object?> get props => [countedInReputation];
}
