import 'package:design_system/gen/assets.gen.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The icons of the Kezin Figma file, page `00 — Foundations`: one value per
/// `Shared/Icon/*` component, named after it in lowerCamelCase. Outline and
/// filled glyphs are separate values because Figma models them as separate
/// components.
///
/// Render a value with `KezinIcon`. The SVG files are unmodified Figma
/// exports, referenced through the generated `Assets` (flutter_gen), so a
/// missing or renamed file is a compile error. To add an icon, export its
/// component, run the generator, declare the value here and it appears on
/// the Icons page of the Widgetbook catalogue.
enum KezinIcons {
  add('Shared/Icon/Add'),
  close('Shared/Icon/Close'),
  check('Shared/Icon/Check'),
  search('Shared/Icon/Search'),
  menu('Shared/Icon/Menu'),
  moreVert('Shared/Icon/More Vert'),
  bell('Shared/Icon/Bell'),
  visibility('Shared/Icon/Visibility'),
  visibilityOff('Shared/Icon/VisibilityOff'),
  remove('Shared/Icon/Remove'),
  arrowBack('Shared/Icon/Arrow Back'),
  arrowForward('Shared/Icon/Arrow Forward'),
  expandMore('Shared/Icon/Expand More'),
  expandLess('Shared/Icon/Expand Less'),
  person('Shared/Icon/Person'),
  feedOutline('Shared/Icon/Feed/Outline'),
  feedFilled('Shared/Icon/Feed/Filled'),
  plansOutline('Shared/Icon/Plans/Outline'),
  plansFilled('Shared/Icon/Plans/Filled'),
  chatsOutline('Shared/Icon/Chats/Outline'),
  chatsFilled('Shared/Icon/Chats/Filled'),
  profileOutline('Shared/Icon/Profile/Outline'),
  profileFilled('Shared/Icon/Profile/Filled'),
  venus('Shared/Icon/Venus'),
  openInNew('Shared/Icon/Open In New'),
  clock('Shared/Icon/Clock'),
  mapPin('Shared/Icon/MapPin'),
  chart('Shared/Icon/Chart'),
  bookmark('Shared/Icon/Bookmark'),
  bookmarkFilled('Shared/Icon/BookmarkFilled'),
  image('Shared/Icon/Image'),
  statusSuccess('Shared/Icon/Status/Success'),
  statusError('Shared/Icon/Status/Error'),
  statusEmpty('Shared/Icon/Status/Empty'),
  statusOffline('Shared/Icon/Status/Offline'),
  statusLoading('Shared/Icon/Status/Loading'),
  info('Shared/Icon/Info'),
  warning('Shared/Icon/Warning'),
  error('Shared/Icon/Error'),
  offline('Shared/Icon/Offline'),
  camera('Shared/Icon/Camera'),
  settings('Shared/Icon/Settings'),
  pencil('Shared/Icon/Pencil'),
  trash('Shared/Icon/Trash'),
  text('Shared/Icon/Text'),
  filter('Shared/Icon/Filter');

  const KezinIcons(this.figmaName);

  static const _assets = $AssetsIconsKezinGen();

  /// The package that bundles the icon assets.
  static const String package = Assets.package;

  /// Name of the Figma component, for example `Shared/Icon/Arrow Back`.
  final String figmaName;

  /// Reads and parses the SVG files of [icons] into the flutter_svg cache.
  ///
  /// `KezinIcon` then finds the parsed icon in memory instead of reading the
  /// asset bundle and parsing the file after its first build, so the icon
  /// shows at once. Await it before `runApp` with the icons of the first
  /// screen (bottom navigation, app bars). The cache key matches `KezinIcon`
  /// because neither sets an `SvgTheme`. An icon that fails to load is
  /// skipped here; `KezinIcon` loads it again and reports the error itself.
  static Future<void> precache(Iterable<KezinIcons> icons) => Future.wait([
    for (final icon in icons)
      SvgAssetLoader(
        icon.assetPath,
        packageName: package,
      ).loadBytes(null).then<void>((_) {}, onError: (Object _) {}),
  ]);

  /// Generated reference to the SVG file of this icon.
  SvgGenImage get asset => switch (this) {
    KezinIcons.add => _assets.add,
    KezinIcons.close => _assets.close,
    KezinIcons.check => _assets.check,
    KezinIcons.search => _assets.search,
    KezinIcons.menu => _assets.menu,
    KezinIcons.moreVert => _assets.moreVert,
    KezinIcons.bell => _assets.bell,
    KezinIcons.visibility => _assets.visibility,
    KezinIcons.visibilityOff => _assets.visibilityOff,
    KezinIcons.remove => _assets.remove,
    KezinIcons.arrowBack => _assets.arrowBack,
    KezinIcons.arrowForward => _assets.arrowForward,
    KezinIcons.expandMore => _assets.expandMore,
    KezinIcons.expandLess => _assets.expandLess,
    KezinIcons.person => _assets.person,
    KezinIcons.feedOutline => _assets.feedOutline,
    KezinIcons.feedFilled => _assets.feedFilled,
    KezinIcons.plansOutline => _assets.plansOutline,
    KezinIcons.plansFilled => _assets.plansFilled,
    KezinIcons.chatsOutline => _assets.chatsOutline,
    KezinIcons.chatsFilled => _assets.chatsFilled,
    KezinIcons.profileOutline => _assets.profileOutline,
    KezinIcons.profileFilled => _assets.profileFilled,
    KezinIcons.venus => _assets.venus,
    KezinIcons.openInNew => _assets.openInNew,
    KezinIcons.clock => _assets.clock,
    KezinIcons.mapPin => _assets.mapPin,
    KezinIcons.chart => _assets.chart,
    KezinIcons.bookmark => _assets.bookmark,
    KezinIcons.bookmarkFilled => _assets.bookmarkFilled,
    KezinIcons.image => _assets.image,
    KezinIcons.statusSuccess => _assets.statusSuccess,
    KezinIcons.statusError => _assets.statusError,
    KezinIcons.statusEmpty => _assets.statusEmpty,
    KezinIcons.statusOffline => _assets.statusOffline,
    KezinIcons.statusLoading => _assets.statusLoading,
    KezinIcons.info => _assets.info,
    KezinIcons.warning => _assets.warning,
    KezinIcons.error => _assets.error,
    KezinIcons.offline => _assets.offline,
    KezinIcons.camera => _assets.camera,
    KezinIcons.settings => _assets.settings,
    KezinIcons.pencil => _assets.pencil,
    KezinIcons.trash => _assets.trash,
    KezinIcons.text => _assets.text,
    KezinIcons.filter => _assets.filter,
  };

  /// Path of the SVG file inside the [package].
  String get assetPath => asset.path;
}
