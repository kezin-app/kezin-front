import 'package:client_feed/src/features/feed/domain/entities/feed_image.dart';
import 'package:equatable/equatable.dart';

/// The organizer block of a card: public stats only (BRQ-03 R9).
class FeedOrganizer extends Equatable {
  const FeedOrganizer({
    required this.userId,
    required this.name,
    required this.isCommercial,
    required this.eventsCreated,
    this.avatar,
    this.attendanceRatePercent,
  });

  final String userId;
  final String name;
  final FeedImage? avatar;
  final bool isCommercial;
  final int eventsCreated;

  /// Null until 3 recorded events: shown as "—" (BRQ-02 R3).
  final int? attendanceRatePercent;

  @override
  List<Object?> get props => [
    userId,
    name,
    avatar,
    isCommercial,
    eventsCreated,
    attendanceRatePercent,
  ];
}
