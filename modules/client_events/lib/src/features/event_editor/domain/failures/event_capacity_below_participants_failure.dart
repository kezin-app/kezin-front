import 'package:core/core.dart';

/// `EVENT_CAPACITY_BELOW_PARTICIPANTS` (409): the capacity is below the
/// number of people who joined (BRQ-04 A9, AC6).
final class EventCapacityBelowParticipantsFailure extends Failure {
  const EventCapacityBelowParticipantsFailure({
    required super.source,
    super.details,
    this.joinedCount,
  });

  /// The participants joined at the refusal; null when it could not be read.
  final int? joinedCount;

  @override
  List<Object?> get props => [...super.props, joinedCount];
}
