import 'package:equatable/equatable.dart';

/// The active private link of a Private Event, as its Organizer sees it
/// (BRQ-07 S3, R11, 4.7).
class PrivateLink extends Equatable {
  const PrivateLink({
    required this.url,
    required this.usesCount,
    required this.validUntil,
    this.expiresAt,
    this.maxUses,
  });

  /// The full link with its token; the one place it is shown.
  final String url;

  /// Null: no expiry date (the link still ends at the event start).
  final DateTime? expiresAt;

  /// Null: no use limit.
  final int? maxUses;

  /// People who joined through the link.
  final int usesCount;

  /// The earlier of the expiry date and the event start.
  final DateTime validUntil;

  @override
  List<Object?> get props => [url, expiresAt, maxUses, usesCount, validUntil];
}

/// The limits of a link; null clears a limit (BRQ-07 S3 step 2).
class PrivateLinkLimits extends Equatable {
  const PrivateLinkLimits({this.expiresAt, this.maxUses});

  final DateTime? expiresAt;
  final int? maxUses;

  @override
  List<Object?> get props => [expiresAt, maxUses];
}
