import 'package:shared/admin_navigation.dart';

/// What a new browser address does to the unsaved input (BRQ-13 R16).
abstract final class AdminLeaveRules {
  /// What to ask before going from [from] to [to], or null when nothing is
  /// lost and no section is left behind with input on screen.
  static AdminLeaveKind? of(AdminUnsavedChanges unsaved, Uri from, Uri to) {
    if (from.path == to.path || !unsaved.hasUnsaved) return null;
    // Out of the shell (sign-in, the root) every screen goes.
    if (to.pathSegments.firstOrNull != from.pathSegments.firstOrNull) {
      return AdminLeaveKind.discard;
    }
    final target = AdminUnsavedChanges.sectionOf(to.toString());
    final drops = unsaved.dirtyForms.any((form) {
      final location = form.location;
      // A dialog closes with the screen below it.
      if (location == null) return true;
      // The screens of the other sections stay as they are; so does a screen
      // on the way to the new one.
      return AdminUnsavedChanges.sectionOf(location) == target &&
          to.path != location &&
          !to.path.startsWith('$location/');
    });
    if (drops) return AdminLeaveKind.discard;
    return unsaved.hasVisibleUnsaved &&
            target != AdminUnsavedChanges.sectionOf(from.toString())
        ? AdminLeaveKind.switchSection
        : null;
  }
}
