// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminAppLocalizationsEn extends AdminAppLocalizations {
  AdminAppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String adminAppTitle(String appName) {
    return '$appName Admin';
  }

  @override
  String get logout => 'Sign out';

  @override
  String get logoutTitle => 'Sign out?';

  @override
  String get logoutMessage =>
      'You will need to sign in again to use the admin.';

  @override
  String get unsavedDiscardTitle => 'Discard unsaved changes?';

  @override
  String get unsavedDiscardMessage =>
      'What you entered has not been saved and will be lost.';

  @override
  String get unsavedDiscard => 'Discard changes';

  @override
  String get unsavedKeepEditing => 'Keep editing';

  @override
  String get unsavedSwitchTitle => 'Leave unsaved changes?';

  @override
  String get unsavedSwitchMessage =>
      'What you entered is not saved. It stays in its section while the app is open; reloading or signing out loses it.';

  @override
  String get unsavedSwitch => 'Switch section';

  @override
  String get logoutUnsavedMessage =>
      'You have unsaved changes and signing out discards them.';

  @override
  String get cancel => 'Cancel';

  @override
  String get sessionLoadFailureTitle => 'Unable to load the admin session';

  @override
  String get retry => 'Try again';

  @override
  String get account => 'Account';

  @override
  String get adminNavigation => 'Admin sections';

  @override
  String get desktopGateTitle => 'Use a desktop browser';

  @override
  String desktopGateDescription(int minWidth) {
    return 'The admin panel works in a window at least $minWidth px wide. Open it on a computer or widen the browser window.';
  }

  @override
  String get desktopGateSemanticsLabel =>
      'The admin panel is available only in a desktop browser';

  @override
  String get sectionModeration => 'Moderation';

  @override
  String get sectionUsers => 'Users';

  @override
  String get sectionEvents => 'Events';

  @override
  String get sectionPlaces => 'Places';

  @override
  String get sectionMetrics => 'Metrics';

  @override
  String get sectionCompliance => 'Compliance';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleModerator => 'Moderator';

  @override
  String get roleSupport => 'Support';

  @override
  String get homeEmptyTitle => 'Welcome to the admin panel';

  @override
  String get homeEmptyDescription => 'Choose a section in the sidebar.';

  @override
  String get pageNotFoundTitle => 'Page not found';

  @override
  String get pageNotFoundDescription => 'Choose a section in the sidebar.';

  @override
  String sidebarBadgeLabel(int count) {
    return 'New: $count';
  }

  @override
  String get accountMenuSemanticLabel => 'Account menu';
}
