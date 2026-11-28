import 'package:shared/admin_navigation.dart';

abstract final class AdminAppNavigationPaths {
  static const root = '/';
  static const splashSegment = 'splash';
  static const homeSegment = 'home';

  /// The empty home of the shell (`/home`).
  static const adminHomeSegment = '';

  /// A section of the shell: one path segment under `/home`, the segment
  /// of an `AdminSection`. Routes an owning module registers use the same
  /// segment and are listed before this catch-all.
  static const sectionSegment = ':section';

  static const home = '/$homeSegment';

  static String section(AdminSection section) => '$home/${section.segment}';
}
