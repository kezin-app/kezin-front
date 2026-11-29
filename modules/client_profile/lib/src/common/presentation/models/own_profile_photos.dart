import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The photo actions of the own profile (BRQ-02 S9), given by the Profile
/// tab: the taps open the action sheet, or the picker when there is no photo.
class OwnProfilePhotos {
  const OwnProfilePhotos({
    this.upload = KezinProfileUpload.none,
    this.uploadProgress,
    this.hideAvatar = false,
    this.hideCover = false,
    this.onAvatarTap,
    this.onCoverTap,
  });

  final KezinProfileUpload upload;
  final double? uploadProgress;

  /// The avatar was removed: initials show at once.
  final bool hideAvatar;

  /// The cover was removed: the mountain cover shows at once.
  final bool hideCover;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onCoverTap;
}
