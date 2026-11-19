import 'package:flutter/widgets.dart';

/// One photo of `Shared/Gallery`: its [image] provider and the [alt] that
/// names it for screen readers.
@immutable
class KezinGalleryImage {
  const KezinGalleryImage({required this.image, this.alt, this.errorMessage});

  final ImageProvider image;

  /// Figma `Alt` of the nested `Shared/Image`; null makes it decorative.
  final String? alt;

  /// Figma `Error Message` of the nested `Shared/Image`.
  final String? errorMessage;
}
