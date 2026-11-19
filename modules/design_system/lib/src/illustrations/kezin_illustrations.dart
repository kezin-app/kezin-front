import 'package:design_system/gen/assets.gen.dart';

/// The status illustrations of the Kezin Figma file: one value per `Type`
/// of `Shared/Illustration/Status` (page `01 — Base · Shared`), named after
/// it in lowerCamelCase.
///
/// Render a value with `KezinIllustration`. The SVG files are unmodified
/// Figma exports, referenced through the generated `Assets` (flutter_gen).
/// Their colours are the Figma variables they are bound to; the widget
/// repaints them in the current theme.
enum KezinIllustrations {
  success('Success'),
  warning('Warning'),
  error('Error'),
  info('Info'),
  pending('Pending'),
  offline('Offline'),
  serverError('Server Error'),
  empty('Empty'),
  notFound('Not Found'),
  celebrate('Celebrate'),
  ageRestricted('Age Restricted'),
  blocked('Blocked'),
  updateRequired('Update Required'),
  inviteInvalid('Invite Invalid'),
  rateLimited('Rate Limited'),
  deleting('Deleting'),
  locationOff('Location Off'),
  cameraOff('Camera Off'),
  photosOff('Photos Off');

  const KezinIllustrations(this.figmaType);

  static const _assets = $AssetsIllustrationsStatusGen();

  /// The package that bundles the illustration assets.
  static const String package = Assets.package;

  /// The Figma `Type` of the scene, for example `Server Error`.
  final String figmaType;

  /// Generated reference to the SVG file of this scene.
  SvgGenImage get asset => switch (this) {
    KezinIllustrations.success => _assets.success,
    KezinIllustrations.warning => _assets.warning,
    KezinIllustrations.error => _assets.error,
    KezinIllustrations.info => _assets.info,
    KezinIllustrations.pending => _assets.pending,
    KezinIllustrations.offline => _assets.offline,
    KezinIllustrations.serverError => _assets.serverError,
    KezinIllustrations.empty => _assets.empty,
    KezinIllustrations.notFound => _assets.notFound,
    KezinIllustrations.celebrate => _assets.celebrate,
    KezinIllustrations.ageRestricted => _assets.ageRestricted,
    KezinIllustrations.blocked => _assets.blocked,
    KezinIllustrations.updateRequired => _assets.updateRequired,
    KezinIllustrations.inviteInvalid => _assets.inviteInvalid,
    KezinIllustrations.rateLimited => _assets.rateLimited,
    KezinIllustrations.deleting => _assets.deleting,
    KezinIllustrations.locationOff => _assets.locationOff,
    KezinIllustrations.cameraOff => _assets.cameraOff,
    KezinIllustrations.photosOff => _assets.photosOff,
  };

  /// Path of the SVG file inside [package].
  String get assetPath => asset.path;
}
