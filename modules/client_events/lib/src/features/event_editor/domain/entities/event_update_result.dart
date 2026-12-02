import 'package:equatable/equatable.dart';

/// What the server answered to an edit (BRQ-04 S2, A16).
class EventUpdateResult extends Equatable {
  const EventUpdateResult({
    required this.hiddenPendingReview,
    required this.participantsNotified,
  });

  /// A changed title or description matched a stop word: the event is hidden
  /// until a moderator decides (A16).
  final bool hiddenPendingReview;
  final bool participantsNotified;

  @override
  List<Object?> get props => [hiddenPendingReview, participantsNotified];
}
