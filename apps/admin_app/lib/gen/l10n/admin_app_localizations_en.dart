// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminAppLocalizationsEn extends AdminAppLocalizations {
  AdminAppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get adminAppTitle => 'Kezin Admin';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get users => 'Users';

  @override
  String get logout => 'Log out';

  @override
  String get logoutTitle => 'Log out?';

  @override
  String get logoutMessage =>
      'You will need to sign in again to access the admin panel.';

  @override
  String get cancel => 'Cancel';

  @override
  String get devTalkerOpen => 'Open Talker';

  @override
  String get devTalkerDockLeft => 'Move Talker control to the right';

  @override
  String get devTalkerDockRight => 'Move Talker control to the left';

  @override
  String get adminAccessRequired => 'Only administrators can sign in.';

  @override
  String get sessionLoadFailureTitle => 'Unable to load the admin session';

  @override
  String get sessionLoadFailureMessage =>
      'Check your connection and try again.';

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
    return 'Kezin Admin works in a window at least $minWidth px wide. Open it on a computer or widen the browser window.';
  }

  @override
  String get desktopGateSemanticsLabel =>
      'Kezin Admin is available only in a desktop browser';
}
