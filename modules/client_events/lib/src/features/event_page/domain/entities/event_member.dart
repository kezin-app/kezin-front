import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:equatable/equatable.dart';

/// A person in the members list of an event: display name and avatar only
/// (BRQ-05 R11).
class EventMember extends Equatable {
  const EventMember({
    required this.userId,
    required this.name,
    required this.isOrganizer,
    this.avatar,
    this.isDeleted = false,
  });

  final String userId;
  final String name;
  final bool isOrganizer;
  final EventImage? avatar;

  /// A deleted account shows its localized name and no profile to open.
  final bool isDeleted;

  @override
  List<Object?> get props => [userId, name, isOrganizer, avatar, isDeleted];
}

/// One page of the members list.
class EventMemberPage extends Equatable {
  const EventMemberPage({required this.members, required this.hasNext});

  final List<EventMember> members;
  final bool hasNext;

  @override
  List<Object?> get props => [members, hasNext];
}
