import 'package:equatable/equatable.dart';

/// What anyone holding a private link may see (BRQ-07 R6, AC10): never the
/// address, Meeting Point, participants or chat.
sealed class PrivateLinkPreview extends Equatable {
  const PrivateLinkPreview();
}

/// A valid link: title, start, Organizer name; the event is "Private".
final class PrivateLinkPreviewActive extends PrivateLinkPreview {
  const PrivateLinkPreviewActive({
    required this.title,
    required this.startAt,
    required this.organizerName,
  });

  final String title;
  final DateTime startAt;
  final String organizerName;

  @override
  List<Object?> get props => [title, startAt, organizerName];
}

/// The link was active when its event was cancelled: the title only
/// (BRQ-12 A11).
final class PrivateLinkPreviewCancelled extends PrivateLinkPreview {
  const PrivateLinkPreviewCancelled({required this.title});

  final String title;

  @override
  List<Object?> get props => [title];
}

/// The result of opening a private link as a signed-in user.
sealed class PrivateLinkRedemption extends Equatable {
  const PrivateLinkRedemption();
}

/// The right to join is granted; the event page opens.
final class PrivateLinkAccepted extends PrivateLinkRedemption {
  const PrivateLinkAccepted({
    required this.eventId,
    required this.alreadyMember,
  });

  final String eventId;
  final bool alreadyMember;

  @override
  List<Object?> get props => [eventId, alreadyMember];
}

final class PrivateLinkRedemptionCancelled extends PrivateLinkRedemption {
  const PrivateLinkRedemptionCancelled({required this.title});

  final String title;

  @override
  List<Object?> get props => [title];
}
