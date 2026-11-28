import 'package:equatable/equatable.dart';

/// A person a case names: the reporter or the owner of the target
/// (`PersonRef`). A deleted account has no avatar and the server's
/// localized "Deleted user" name.
final class CasePerson extends Equatable {
  const CasePerson({
    required this.userId,
    required this.displayName,
    required this.isDeleted,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final bool isDeleted;

  /// A short-lived signed URL, never a public one (BRQ-11 R10).
  final String? avatarUrl;

  @override
  List<Object?> get props => [userId, displayName, isDeleted, avatarUrl];
}

/// An image of a case: evidence or a snapshot photo (`MediaImage`). The
/// [url] is the case's signed URL, also for a hidden photo (BRQ-11 R10).
final class CaseImage extends Equatable {
  const CaseImage({
    required this.url,
    required this.width,
    required this.height,
    this.altText,
  });

  final String url;
  final int width;
  final int height;
  final String? altText;

  @override
  List<Object?> get props => [url, width, height, altText];
}
