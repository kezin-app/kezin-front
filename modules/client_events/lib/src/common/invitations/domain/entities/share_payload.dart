import 'package:equatable/equatable.dart';

/// What the OS share sheet gets for an event (BRQ-07 S1): the text in the
/// interface language with the link the access level allows.
class SharePayload extends Equatable {
  const SharePayload({
    required this.hasLink,
    required this.subject,
    required this.text,
    required this.canManageLink,
    this.url,
  });

  /// False for a Private Event without an active private link (A1).
  final bool hasLink;
  final String? url;
  final String subject;
  final String text;

  /// The Organizer of a Private Event may create the missing link.
  final bool canManageLink;

  @override
  List<Object?> get props => [hasLink, url, subject, text, canManageLink];
}
